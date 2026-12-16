<?php
// VULNERABLE (intentional): reversible password-encryption key, HARDCODED in source.
// Passwords are stored as HEX(AES_ENCRYPT(password, UNIDESK_PW_KEY)). Anyone who can
// read this file (via the file-upload web shell, command injection, or source
// disclosure) can decrypt every stored password:
//   SELECT AES_DECRYPT(UNHEX(password), 'un1desk-l3gacy-aes-key') FROM users;
// Real fix: store a one-way salted hash (bcrypt/Argon2); never reversibly encrypt.
define('UNIDESK_PW_KEY', 'un1desk-l3gacy-aes-key');
