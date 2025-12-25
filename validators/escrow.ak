use aiken/collection/list
use aiken/crypto.{VerificationKeyHash}
use cardano/address.{Address, Script}
use cardano/assets
use cardano/transaction.{Output, OutputReference, Transaction}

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
