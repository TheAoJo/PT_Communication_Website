<?php
require_once __DIR__ . '/../config/db.php';

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

function current_user(): ?array {
    return $_SESSION['user'] ?? null;
}

function require_login(): array {
    $u = current_user();
    if (!$u) {
        header('Location: login.php');
        exit;
    }
    return $u;
}

function require_role(string $role): array {
    $u = require_login();
    if (($u['role'] ?? '') !== $role) {
        header('Location: login.php');
        exit;
    }
    return $u;
}
