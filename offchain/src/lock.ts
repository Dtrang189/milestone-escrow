import { MeshTxBuilder, deserializeAddress, resolvePlutusScriptAddress } from '@meshsdk/core';
import { getScript, getWallet } from './common';

async function main() {
  const wallet = getWallet(process.env.FUNDER_MNEMONIC);
  const address = (await wallet.getUnusedAddresses())[0];
  const funderPkh = deserializeAddress(address).pubKeyHash;

  // Example addresses (replace with real ones)
  const reviewerPkh = funderPkh; // Self-review for test
  const contractorPkh = funderPkh; // Self-pay for test
  
  const script = getScript();
  const scriptAddress = resolvePlutusScriptAddress(script, 0); // Preprod
  // We can just use the script credential to lock.

  const datum = {
      alternative: 0,
      fields: [
          funderPkh,       // Funder's PKH
          contractorPkh,   // Contractor's PKH
          reviewerPkh,     // Reviewer's PKH
          2,               // milestone_count: Total number of milestones
          0,               // current_milestone: Starts at 0
          1000000,         // amount_per_milestone: 1 ADA
      ]
  };

  const txBuilder = new MeshTxBuilder({
    fetcher: undefined, 
    submitter: undefined, 
  });

  // To Lock funds, we simply send ADA to the Script Address with the Initial Datum.
  console.log("Constructing Lock Transaction...");
  // Example code for reference (requires provider):
  // await txBuilder
  //   .txOut(scriptAddress, [{ unit: "lovelace", quantity: "3000000" }]) // Lock 3 ADA total (2 milestones + buffer)
  //   .txOutDatumHashValue(datum) // Attach the initial state
  //   .changeAddress(address)
  //   .complete();
  
  console.log("Note: Configure a Blockfrost provider in 'common.ts' to execute.");
}

main();
