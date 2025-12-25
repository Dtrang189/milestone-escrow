import { MeshTxBuilder, deserializeAddress, resolvePlutusScriptAddress } from '@meshsdk/core';
import { getScript, getWallet } from './common';

async function main() {
  const wallet = getWallet(process.env.REVIEWER_MNEMONIC);
  const reviewerAddress = (await wallet.getUnusedAddresses())[0];
  const reviewerPkh = deserializeAddress(reviewerAddress).pubKeyHash;
  
  const script = getScript();
  const scriptAddress = resolvePlutusScriptAddress(script, 0);

  console.log(`Reviewer: ${reviewerAddress}`);
  console.log(`Script Address: ${scriptAddress}`);

  // Mock UTxO fetching
  const scriptUtxo = {
    input: {
        outputIndex: 0,
        txHash: "0000000000000000000000000000000000000000000000000000000000000000"
    },
    output: {
        address: scriptAddress,
        amount: [{ unit: "lovelace", quantity: "3000000" }],
    }
  };

  const oldDatum = {
      alternative: 0,
      fields: [
          reviewerPkh,
          reviewerPkh,
          reviewerPkh,
          2,
          0,
          1000000
      ]
  };

  const newDatum = {
      ...oldDatum,
      fields: [
          ...oldDatum.fields.slice(0, 4),
          1,
          oldDatum.fields[5]
      ]
  };

  const redeemer = { data: { alternative: 0, fields: [] } };

  console.log("Constructing Release Transaction (MeshTxBuilder V1.9.0)...");
  
  // Initialize the Transaction Builder. 
  // In a real application, you would pass a 'fetcher' (like BlockfrostProvider) here 
  // to automatically query the chain for protocol parameters and UTxOs.
  const txBuilder = new MeshTxBuilder({
    fetcher: undefined, // Mocked for demonstration
    submitter: undefined, 
  });

  const payVal = 1000000; // Amount to pay contractor
  const remVal = 3000000 - payVal; // Remaining amount to return to script

  await txBuilder
    // **Step 1: Define the Script Input**
    // Important for Mesh v1.9.0 with Plutus V3: 
    // You MUST call .spendingPlutusScript("V3") BEFORE .txIn() to tell the builder 
    // that the upcoming input is a smart contract script, not a regular pubkey input.
    .spendingPlutusScript("V3")
    .txIn(
        scriptUtxo.input.txHash,
        scriptUtxo.input.outputIndex,
        scriptUtxo.output.amount,
        scriptUtxo.output.address
    )
    // Provide the actual script code (compiled binary) needed for validation
    .txInScript(script.code)
    // Provide the input Datum (the current state of the UTxO being spent)
    .txInDatumValue(oldDatum)
    // Provide the Redeemer (the action we are taking: Release)
    .txInRedeemerValue(redeemer)
    
    // **Step 2: Define Outputs**
    // Output 1: Pay the Contractor their milestone payment
    .txOut(reviewerAddress, [{ unit: "lovelace", quantity: payVal.toString() }])
    
    // Output 2: Return remaining funds to the Script Address (Continuing Output)
    // This keeps the contract alive for the next milestone.
    .txOut(scriptAddress, [{ unit: "lovelace", quantity: remVal.toString() }])
    // Attach the NEW Datum (incremented milestone count) to this output
    .txOutDatumHashValue(newDatum)
    
    // **Step 3: Signatures and Change**
    // The Reviewer must sign this transaction for the validator to approve it.
    .requiredSignerHash(reviewerPkh)
    // Send any left-over ADA (transaction fees changes) back to the Reviewer's wallet
    .changeAddress(reviewerAddress)
    
    // **Step 4: Build**
    // This compiles the transaction into a hex string, ready to be signed and submitted.
    .complete();
    
  console.log("Transaction Hex built successfully (mocked mode).");
}

main().catch(console.error);
