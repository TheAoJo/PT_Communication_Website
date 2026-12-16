<?php
// UniDesk database connection (lab). Credentials intentionally left in source.

// The reversible password-encryption key lives in a separate secrets file.
// (Still in source — an attacker who reads config/secret.php can decrypt every password.)
require_once __DIR__ . '/secret.php';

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
