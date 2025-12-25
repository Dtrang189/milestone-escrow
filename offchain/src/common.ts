import { MeshWallet, PlutusScript } from '@meshsdk/core';
import * as fs from 'fs';
import * as path from 'path';
import dotenv from 'dotenv';

dotenv.config({ path: path.resolve(__dirname, '../.env') });

export const getBlueprint = () => {
  const jsonPath = path.resolve(__dirname, '../../plutus.json');
  return JSON.parse(fs.readFileSync(jsonPath, 'utf8'));
};

// Hardcoded for demo if env not set, but user should set them.
export const getWallet = (mnemonic?: string) => {
  if (mnemonic) {
    return new MeshWallet({
        networkId: 0, // Preprod/Testnet
        fetcher: undefined, // Need a provider if we want to query chain.
        submitter: undefined,
        key: {
            type: 'mnemonic',
            words: mnemonic.split(' '),
        },
    });
  }
  // Fallback to generating a random one
  console.log("No mnemonic provided, generating a new one...");
  const mnemonicWords = MeshWallet.brew() as unknown as string[]; 
  return new MeshWallet({
    networkId: 0,
    key: {
      type: 'mnemonic',
      words: mnemonicWords,
    }
  });
};

export const getScript = (): PlutusScript => {
    const bp = getBlueprint();
    return {
        code: bp.validators[0].compiledCode,
        version: "V3",
    };
};
