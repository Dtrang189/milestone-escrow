use aiken/collection/list
use aiken/crypto.{VerificationKeyHash}
use cardano/address.{Address, Script, VerificationKey}
use cardano/assets
use cardano/transaction.{
  InlineDatum, Input, NoDatum, Output, OutputReference, Transaction,
}

pub type EscrowDatum {
  funder: VerificationKeyHash,
  contractor: VerificationKeyHash,
  reviewer: VerificationKeyHash,
  milestone_count: Int,
  current_milestone: Int,
  amount_per_milestone: Int,
}

pub type EscrowAction {
  Release
  Cancel
}

validator escrow {
  spend(
    datum: Option<EscrowDatum>,
    redeemer: EscrowAction,
    own_ref: OutputReference,
    self: Transaction,
  ) {
    expect Some(datum) = datum
    let Transaction { outputs, extra_signatories, .. } = self

    when redeemer is {
      Release -> {
        // Logic for Release:
        // 1. Must be signed by Reviewer
        // 2. Must pay 'amount_per_milestone' to 'contractor'
        // 3. If remaining milestones > 0, must pay remaining back to script with updated datum

        let signed_by_reviewer = list.has(extra_signatories, datum.reviewer)

        expect signed_by_reviewer

        // Find the output paying to the contractor
        let payment_to_contractor =
          list.find(
            outputs,
            fn(output) {
              output.address.payment_credential == VerificationKey(
                datum.contractor,
              )
            },
          )

        expect Some(contractor_output) = payment_to_contractor
        let amount_paid = assets.lovelace_of(contractor_output.value)

        expect amount_paid >= datum.amount_per_milestone

        if datum.current_milestone < datum.milestone_count {
          // Must send rest back to script
          // Find script output
          expect Some(own_input) =
            list.find(
              self.inputs,
              fn(input) { input.output_reference == own_ref },
            )
          let own_address = own_input.output.address

          let script_output =
            list.find(outputs, fn(output) { output.address == own_address })

          expect Some(continuing_output) = script_output
          expect
            list.has(
              [continuing_output.datum],
              InlineDatum(
                EscrowDatum {
                  ..datum,
                  current_milestone: datum.current_milestone + 1,
                },
              ),
            )
          True
        } else {
          // Last milestone, we just need to ensure the contractor got paid (already checked)
          // and we don't care about the rest (consumed/dust)
          True
        }
      }

      Cancel -> {
        // Logic for Cancel:
        // 1. Must be signed by Funder AND Reviewer (Simulating 'dispute resolution' or 'mutual agreement')
        let signed_by_funder = list.has(extra_signatories, datum.funder)
        let signed_by_reviewer = list.has(extra_signatories, datum.reviewer)

        signed_by_funder && signed_by_reviewer
      }
    }
  }

  else(_) {
    fail
  }
}

// Tests

test release_success() {
  let funder = #"00000000000000000000000000000000000000000000000000000001"
  let contractor = #"00000000000000000000000000000000000000000000000000000002"
  let reviewer = #"00000000000000000000000000000000000000000000000000000003"
  let datum =
    EscrowDatum {
      funder,
      contractor,
      reviewer,
      milestone_count: 2,
      current_milestone: 1,
      amount_per_milestone: 1000,
    }

  let own_ref = OutputReference { transaction_id: #"00", output_index: 0 }
  // Script Input
  let script_address =
    Address { payment_credential: Script(#"99"), stake_credential: None }
  let own_input =
    Input {
      output_reference: own_ref,
      output: Output {
        address: script_address,
        value: assets.zero,
        datum: InlineDatum(datum),
        reference_script: None,
      },
    }

  // Outputs
  let contractor_output =
    Output {
      address: Address {
        payment_credential: VerificationKey(contractor),
        stake_credential: None,
      },
      value: assets.from_lovelace(1000),
      datum: NoDatum,
      reference_script: None,
    }
  let script_output =
    Output {
      address: script_address,
      value: assets.from_lovelace(1000),
      // Remaining funds
      datum: InlineDatum(EscrowDatum { ..datum, current_milestone: 2 }),
      reference_script: None,
    }

  let tx =
    Transaction {
      ..transaction.placeholder,
      inputs: [own_input],
      outputs: [contractor_output, script_output],
      extra_signatories: [reviewer],
    }

  escrow.spend(Some(datum), Release, own_ref, tx)
}

test cancel_success() {
  let funder = #"00000000000000000000000000000000000000000000000000000001"
  let contractor = #"00000000000000000000000000000000000000000000000000000002"
  let reviewer = #"00000000000000000000000000000000000000000000000000000003"
  let datum =
    EscrowDatum {
      funder,
      contractor,
      reviewer,
      milestone_count: 2,
      current_milestone: 1,
      amount_per_milestone: 1000,
    }

  let own_ref = OutputReference { transaction_id: #"00", output_index: 0 }
  let tx =
    Transaction {
      ..transaction.placeholder,
      extra_signatories: [funder, reviewer],
    }

  escrow.spend(Some(datum), Cancel, own_ref, tx)
}
