<?php
require_once __DIR__ . '/includes/auth.php';
require_once __DIR__ . '/includes/layout.php';

$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // VULNERABLE (intentional): a naive blacklist filter (strips "or" and "--") is the
    // only defense, then SQL is still built by string concatenation -> SQL injection.
    // Bypass the filter with ' || 1=1# (or UNION-based injection for data extraction).
    $uid = naive_sql_filter($_POST['uid'] ?? '');
    $pw  = naive_sql_filter($_POST['pw'] ?? '');
    // Password stored with REVERSIBLE AES encryption (key in config/secret.php),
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
