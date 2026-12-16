<?php
require_once __DIR__ . '/includes/auth.php';
require_once __DIR__ . '/includes/layout.php';

$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $uid = $_POST['uid'] ?? '';
    $pw  = $_POST['pw'] ?? '';
    // VULNERABLE (intentional): SQL built by string concatenation -> SQL injection.
    // Password stored with REVERSIBLE AES encryption (key hardcoded in config/db.php),
    // not a one-way hash: the stored value can be decrypted back to plaintext.
    $sql = "SELECT * FROM users WHERE email = '$uid' AND password = HEX(AES_ENCRYPT('$pw','" . UNIDESK_PW_KEY . "')) LIMIT 1";
    $res = q($sql);
    $row = ($res instanceof mysqli_result) ? $res->fetch_assoc() : null;
    if ($row) {
        $_SESSION['user'] = $row;
        header('Location: ' . ($row['role'] === 'student' ? 'student_dashboard.php' : 'chair_dashboard.php'));
        exit;
    }
    $error = 'Invalid credentials';
}

render_header('Sign In', null);
?>
<!-- Dev Note: backup_admin_portal.php kept for emergency access -->
<!-- TODO(dev@unidesk.local): rotate the legacy password-encryption key before launch -->
<div class="auth-card">
  <h1>UniDesk</h1>
  <p class="muted">Department Portal</p>
  <?php if ($error): ?><div class="alert"><?= $error ?></div><?php endif; ?>
  <form method="post" action="login.php">
    <label>University ID / Email</label>
    <input type="text" name="uid" autofocus>
    <label>Password</label>
    <input type="password" name="pw">
    <button type="submit">Sign In</button>
  </form>
</div>
<?php render_footer(); ?>
