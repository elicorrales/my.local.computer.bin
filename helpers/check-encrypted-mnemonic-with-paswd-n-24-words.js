// check-encrypted-mnemonic-with-paswd-n-24-words.js
// Usage:
// node check-encrypted-mnemonic-with-paswd-n-24-words.js <encryptedMnemonicBase64> <password> "<verified 24 words>"

const crypto = require('crypto');

async function deriveKey(password, salt) {
  console.log('deriveKey params:', { password, saltLength: salt.length, iterations: 100000, keyLen: 32, hash: 'sha256' });
  return new Promise((resolve, reject) => {
    crypto.pbkdf2(password, salt, 100000, 32, 'sha256', (err, derivedKey) => {
      if (err) reject(err);
      else resolve(derivedKey);
    });
  });
}

async function decryptMnemonic(encryptedBase64, password) {
  const encryptedBuffer = Buffer.from(encryptedBase64, 'base64');

  // salt (16 bytes) + iv (12 bytes)
  const salt = encryptedBuffer.slice(0, 16);
  const iv = encryptedBuffer.slice(16, 28);

  // The rest is ciphertext + auth tag (combined)
  const ciphertextAndTag = encryptedBuffer.slice(28);

  console.log('encryptedBuffer length:', encryptedBuffer.length);
  console.log('salt:', salt.toString('hex'));
  console.log('iv:', iv.toString('hex'));
  console.log('ciphertext+tag length:', ciphertextAndTag.length);
  console.log('IV length:', iv.length);
  console.log('ciphertextAndTag length:', ciphertextAndTag.length);

  const key = await deriveKey(password, salt);
  console.log('Password length:', password.length)
  console.log('Derived key:', key.toString('hex'));

  const decipher = crypto.createDecipheriv('aes-256-gcm', key, iv);
  // Auth tag is the last 16 bytes of ciphertextAndTag:
  const authTag = ciphertextAndTag.slice(ciphertextAndTag.length - 16);
  console.log('authTag length:', authTag.length);

  decipher.setAuthTag(authTag);
  console.log('authTag:', authTag.toString('hex'));


  // Ciphertext is everything except the last 16 bytes:
  const ciphertext = ciphertextAndTag.slice(0, ciphertextAndTag.length - 16);

  let decrypted = decipher.update(ciphertext, undefined, 'utf8');
  decrypted += decipher.final('utf8');
  return decrypted;
}



function compareMnemonics(decryptedMnemonic, verifiedMnemonic) {
  const decWords = decryptedMnemonic.trim().toLowerCase().split(/\s+/);
  const verWords = verifiedMnemonic.trim().toLowerCase().split(/\s+/);

  if (decWords.length !== 24 || verWords.length !== 24) {
    throw new Error('Both mnemonics must be exactly 24 words.');
  }

  for (let i = 0; i < 24; i++) {
    if (decWords[i] !== verWords[i]) {
      return false;
    }
  }
  return true;
}

if (require.main === module) {
  (async () => {
    const [encMnemonic, password, verifiedMnemonic] = process.argv.slice(2);

    if (!encMnemonic || !password || !verifiedMnemonic) {
      console.error('Usage: node check-encrypted-mnemonic-with-paswd-n-24-words.js <encryptedMnemonicBase64> <password> "<verified 24 words>"');
      process.exit(1);
    }

    try {
      const decrypted = await decryptMnemonic(encMnemonic, password);
      if (compareMnemonics(decrypted, verifiedMnemonic)) {
        console.log('Success: decrypted mnemonic matches verified 24-word mnemonic.');
      } else {
        console.error('Mismatch: decrypted mnemonic DOES NOT match verified 24-word mnemonic.');
      }
    } catch (e) {
      console.error('Error during decryption or comparison:', e);
      process.exit(1);
    }

  })();
}

