// check-randomness.js
// Node.js helper to analyze randomness of BIP39 mnemonic words

const  bip39Wordlist  = require('./bip39-wordlist.js');

console.log('Wordlist length:', bip39Wordlist.length);

function erfc(x) {
  const z = Math.abs(x);
  const t = 1 / (1 + z / 2);

  const poly = -1.26551223
    + t * (1.00002368
    + t * (0.37409196
    + t * (0.09678418
    + t * (-0.18628806
    + t * (0.27886807
    + t * (-1.13520398
    + t * (1.48851587
    + t * (-0.82215223
    + t * 0.17087277)))))))); 

  const r = t * Math.exp(-z * z + poly);

  return x >= 0 ? r : 2 - r;
}

function chiSquaredTest(bitsArray) {
  const n = bitsArray.length;
  const countOnes = bitsArray.reduce((sum, bit) => sum + bit, 0);
  const countZeros = n - countOnes;

  const expected = n / 2;
  const chi2 = ((countOnes - expected) ** 2) / expected + ((countZeros - expected) ** 2) / expected;

  // p-value calculation (approximate) using erfc for chi-squared with 1 degree of freedom
  const pValue = erfc(Math.sqrt(chi2 / 2));

  return { chi2, pValue, countOnes, countZeros, totalBits: n };
}

function wordsToBits(words) {
  return words
    .map(word => {
      const index = bip39Wordlist.indexOf(word);
      if (index === -1) throw new Error(`Word "${word}" not in BIP39 wordlist`);
      return index.toString(2).padStart(11, '0');
    })
    .join('')
    .split('')
    .map(bit => Number(bit));
}

// NEW: entropy estimation based on BIP39 rules
function estimateEntropy(bitsLength) {
  // BIP39 entropy bits = total bits - checksum bits
  // checksum bits = entropy bits / 32
  // total bits = entropy bits + checksum bits = entropy bits * 33 / 32
  // => entropy bits = total bits * 32 / 33
  return bitsLength * 32 / 33;
}

function analyzeMnemonic(mnemonic) {
  const words = mnemonic.trim().split(/\s+/);
  if (words.length !== 24) {
    throw new Error(`Expected 24 words, got ${words.length}`);
  }
  const bits = wordsToBits(words);

  const bitBalance = {
    totalBits: bits.length,
    countOnes: bits.filter(b => b === 1).length,
    countZeros: bits.filter(b => b === 0).length,
  };
  bitBalance.ratio = bitBalance.countOnes / bitBalance.countZeros;
  bitBalance.deviationFromIdeal = Math.abs(bitBalance.countOnes - bitBalance.countZeros);

  const chiTest = chiSquaredTest(bits);

  const entropyBits = estimateEntropy(bits.length);

  return { bitBalance, chiTest, entropyBits };
}

// CLI execution
if (require.main === module) {
  const input = process.argv[2];
  if (!input) {
    process.stdout.write('Enter/paste your 24 BIP39 words, then press [ENTER]:\n');
    process.stdin.setEncoding('utf8');
    process.stdin.once('data', (data) => {
      try {
        const result = analyzeMnemonic(data);
        console.log('--- Bit Balance Report ---');
        console.log(`Total bits:         ${result.bitBalance.totalBits}`);
        console.log(`Count of "1":       ${result.bitBalance.countOnes}`);
        console.log(`Count of "0":       ${result.bitBalance.countZeros}`);
        console.log(`Ratio (1s / 0s):    ${result.bitBalance.ratio.toFixed(3)}`);
        console.log(`Deviation from ideal (equal 1s and 0s): ${result.bitBalance.deviationFromIdeal} bits.`);
        console.log('--- Chi-Squared Test ---');
        console.log(`Chi-squared statistic: ${result.chiTest.chi2.toFixed(4)}`);
        console.log(`p-value:               ${result.chiTest.pValue.toFixed(6)}`);
        console.log('--- Entropy Estimation ---');
        console.log(`Estimated entropy bits: ${result.entropyBits.toFixed(2)}`);
        if (result.chiTest.pValue < 0.05) {
          console.log('Warning: The distribution of bits may not be random (reject null hypothesis at 5% significance).');
        } else {
          console.log('The bit distribution passes the chi-squared randomness test (cannot reject null hypothesis).');
        }
      } catch (e) {
        console.error('Error:', e.message);
      }
      process.exit(0);
    });
  } else {
    try {
      const result = analyzeMnemonic(input);
      console.log('--- Bit Balance Report ---');
      console.log(`Total bits:         ${result.bitBalance.totalBits}`);
      console.log(`Count of "1":       ${result.bitBalance.countOnes}`);
      console.log(`Count of "0":       ${result.bitBalance.countZeros}`);
      console.log(`Ratio (1s / 0s):    ${result.bitBalance.ratio.toFixed(3)}`);
      console.log(`Deviation from ideal (equal 1s and 0s): ${result.bitBalance.deviationFromIdeal} bits.`);
      console.log('--- Chi-Squared Test ---');
      console.log(`Chi-squared statistic: ${result.chiTest.chi2.toFixed(4)}`);
      console.log(`p-value:               ${result.chiTest.pValue.toFixed(6)}`);
      console.log('--- Entropy Estimation ---');
      console.log(`Estimated entropy bits: ${result.entropyBits.toFixed(2)}`);
      if (result.chiTest.pValue < 0.05) {
        console.log('Warning: The distribution of bits may not be random (reject null hypothesis at 5% significance).');
      } else {
        console.log('The bit distribution passes the chi-squared randomness test (cannot reject null hypothesis).');
      }
    } catch (e) {
      console.error('Error:', e.message);
    }
  }
}

module.exports = { analyzeMnemonic };

