<?php
require_once __DIR__ . '/includes/auth.php';
require_once __DIR__ . '/includes/layout.php';
$user = require_login();
$id = $_GET['id'] ?? '';

render_header('Inquiry', $user);

if (!ctype_digit((string) $id)) {
    echo '<div class="card"><h1>Inquiry not found</h1></div>';
    render_footer();
    exit;
}

// VULNERABLE (intentional): lookup by id ONLY, with no ownership check -> IDOR.
$res = q("SELECT i.*, u.full_name FROM inquiries i JOIN users u ON u.user_id = i.student_id WHERE i.inquiry_id = $id");
$inq = ($res instanceof mysqli_result) ? $res->fetch_assoc() : null;

if (!$inq) {
    echo '<div class="card"><h1>Inquiry not found</h1></div>';
    render_footer();
    exit;
}
?>
<div class="card">
  <!-- subject/message rendered unescaped (stored XSS surface) -->
  <h1><?= $inq['subject'] ?></h1>
  <p class="muted">From <?= htmlspecialchars($inq['full_name']) ?>
     <?= $inq['is_confidential'] ? '&middot; <strong>CONFIDENTIAL</strong>' : '' ?></p>
  <p><?= $inq['message'] ?></p>
</div>
<div class="card">
  <h2>Replies</h2>
  <?php
  $rep = q("SELECT r.*, u.full_name FROM inquiry_replies r JOIN users u ON u.user_id = r.sender_id WHERE r.inquiry_id = $id ORDER BY replied_at");
  if ($rep instanceof mysqli_result) while ($x = $rep->fetch_assoc()): ?>
    <div class="reply"><strong><?= htmlspecialchars($x['full_name']) ?>:</strong> <?= $x['reply_text'] ?></div>
  <?php endwhile; ?>
</div>
<?php render_footer(); ?>
