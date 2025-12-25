import { MeshTxBuilder, deserializeAddress, mConStr0, mConStr1, stringToHex } from '@meshsdk/core';
import { getScript, getWallet } from './common';

async function main() {
  const wallet = getWallet(process.env.FUNDER_MNEMONIC);
  const address = (await wallet.getUnusedAddresses())[0];
  const funderPkh = deserializeAddress(address).pubKeyHash;

  // Example addresses (replace with real ones)
  const reviewerPkh = funderPkh; // Self-review for test
  const contractorPkh = funderPkh; // Self-pay for test
  
  const script = getScript();
  const scriptAddress = deserializeAddress(script.code).pubKeyHash; // Build address from script code... wait Mesh has utils
  // We can just use the script credential to lock.

  const datum = {
      alternative: 0,
      fields: [
          funderPkh,
          contractorPkh,
          reviewerPkh,
          2, // milestone_count
          0, // current_milestone
          1000000, // amount_per_milestone (1 ADA)
      ]
  };

  const txBuilder = new MeshTxBuilder({
    fetcher: undefined, // Need provider
    submitter: undefined, 
  });

  // Since we don't have a provider, this script won't fully execute on network without one.
  // But here is the logic:
  
  console.log("Constructing Lock Transaction...");
  // await txBuilder
  //   .txOut(scriptAddress, [{ unit: "lovelace", quantity: "3000000" }]) // 3 ADA total
  //   .txOutDatumHashValue(datum)
  //   .changeAddress(address)
  //   .complete();
  
  // const signedTx = await wallet.signTx(txBuilder.txHex);
  // const txHash = await wallet.submitTx(signedTx);
  // console.log("Locked funds. TxHash:", txHash);
  
  console.log("Note: Configure a Blockfrost provider in 'common.ts' to execute.");
}

main();
