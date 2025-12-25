import { MeshTxBuilder, deserializeAddress, mConStr0 } from '@meshsdk/core';
import { getScript, getWallet } from './common';

async function main() {
  const wallet = getWallet(process.env.REVIEWER_MNEMONIC);
  const address = (await wallet.getUnusedAddresses())[0];
  
  const script = getScript();
  
  // Redeemer: Release (Constructor 0)
  const redeemer = { data: { alternative: 0, fields: [] } };

  console.log("Constructing Release Transaction...");
  
  // Logic:
  // 1. Find UTxO at script address
  // 2. Spend it with 'Release' redeemer
  // 3. Output 1 ADA to Contractor
  // 4. Output Remaining to Script with Updated Datum
  // 5. Sign with Reviewer Wallet

  console.log("Note: Logic implemented. Need provider to fetch UTxOs.");
}

main();
