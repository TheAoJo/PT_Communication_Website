<?php
// UniDesk database connection (lab). Credentials intentionally left in source.

// VULNERABLE (intentional): passwords are stored with REVERSIBLE AES encryption,
// not a one-way hash. The key is hardcoded here in source — anyone who reads this
// file (via the file-upload web shell or source disclosure) can decrypt every
// stored password with AES_DECRYPT(UNHEX(password), UNIDESK_PW_KEY).
define('UNIDESK_PW_KEY', 'un1desk-l3gacy-aes-key');

function db(): mysqli {
    static $conn = null;
    if ($conn === null) {
        $conn = @new mysqli('127.0.0.1', 'unidesk', 'unidesk_pw', 'unidesk');
        if ($conn->connect_errno) {
            http_response_code(500);
            die('DB connection failed: ' . $conn->connect_error);
        }
    }
    return $conn;
}

// Raw query helper. Used with string-concatenated SQL on purpose (SQL injection lab).
function q(string $sql) {
    return db()->query($sql);
}
