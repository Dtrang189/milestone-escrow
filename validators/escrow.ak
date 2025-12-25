use aiken/collection/list
use aiken/crypto.{VerificationKeyHash}
use cardano/address.{Address, Script, VerificationKey}
use cardano/assets
use cardano/transaction.{
  InlineDatum, Input, NoDatum, Output, OutputReference, Transaction,
}

/// The Escrow Datum holds the state of the contract.
/// It tracks who is involved and the progress of milestones.
pub type EscrowDatum {
  funder: VerificationKeyHash,
  contractor: VerificationKeyHash,
  reviewer: VerificationKeyHash,
  milestone_count: Int,
  current_milestone: Int,
  amount_per_milestone: Int,
}

/// The Redeemer defines the actions that can be taken.
pub type EscrowAction {
  /// Release funds for the current milestone to the contractor.
  Release
  /// Cancel the contract and refund the funder (requires mutual agreement).
  Cancel
}

validator escrow {
  spend(
    datum: Option<EscrowDatum>,
    redeemer: EscrowAction,
    own_ref: OutputReference,
    self: Transaction,
  ) {
    // We expect a datum to be present on the script input.
    expect Some(datum) = datum
    let Transaction { outputs, extra_signatories, .. } = self

    when redeemer is {
      Release -> {
        // Logic for Release:
        // 1. **Authorization**: Must be signed by the designated Reviewer.
        let signed_by_reviewer = list.has(extra_signatories, datum.reviewer)
        expect signed_by_reviewer

        // 2. **Payment Check**: Must pay 'amount_per_milestone' to the 'contractor'.
        // We search the transaction outputs for one paying to the contractor's address.
        let payment_to_contractor =
          list.find(
            outputs,
            fn(output) {
              output.address.payment_credential == VerificationKey(
                datum.contractor,
              )
            },
          )
        // Ensure such an output exists and verify the amount.
        expect Some(contractor_output) = payment_to_contractor
        let amount_paid = assets.lovelace_of(contractor_output.value)
        expect amount_paid >= datum.amount_per_milestone

        // 3. **State Transition**: Handle remaining milestones.
        if datum.current_milestone < datum.milestone_count {
          // Rule: If there are milestones left, the remaining funds must go back to the script.
          // Find the input corresponding to this script execution to check its value.
          expect Some(own_input) =
            list.find(
              self.inputs,
              fn(input) { input.output_reference == own_ref },
            )
          let own_address = own_input.output.address

          // Find the output that sends funds back to this script address.
          let script_output =
            list.find(outputs, fn(output) { output.address == own_address })
          expect Some(continuing_output) = script_output
          // **Security Check**: Value Preservation.
          // Ensure that the script keeps at least (Input Value - Amount Paid).
          // This prevents the transaction from draining the script's funds elsewhere.
          let own_val = assets.lovelace_of(own_input.output.value)
          let cont_val = assets.lovelace_of(continuing_output.value)
          expect cont_val >= own_val - amount_paid

          // **State Update**: Verify the datum on the script output.
          // It must match the old datum but with 'current_milestone' incremented by 1.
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
          // If this was the last milestone, we don't enforce a continuing output.
          // The contract ends, and any dust can be claimed by the transaction builder (or contractor).
          True
        }
      }

      Cancel -> {
        // Logic for Cancel:
        // This is a safety mechanism. Ideally, it requires agreement from both parties.
        // We enforce that BOTH the Funder and the Reviewer must sign to cancel.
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
