<?php
// Legacy emergency admin login — intentionally kept out of the main navigation
// and hinted at only in an HTML comment on login.php (information-gathering stage).
?><!doctype html><html lang="en"><head><meta charset="utf-8">
<title>Legacy Admin Portal &middot; UniDesk</title>
<link rel="stylesheet" href="assets/css/style.css"></head><body>
<div class="auth-card">
  <h1>Legacy Admin Portal</h1>
  <p class="muted">Deprecated emergency access path. This legacy endpoint predates the main portal.</p>
  <form method="post" action="login.php">
    <label>Admin ID</label><input name="uid">
    <label>Password</label><input type="password" name="pw">
    <button>Sign In</button>
  </form>
</div>
</body></html>
