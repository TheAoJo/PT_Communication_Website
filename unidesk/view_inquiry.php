<?php
require_once __DIR__ . '/includes/auth.php';
require_once __DIR__ . '/includes/layout.php';
$user = require_login();
// The inquiry id is base64-encoded in ?ref=. This is obfuscation, NOT access control.
$decoded = base64_decode((string) ($_GET['ref'] ?? ''), true);
$id = ($decoded !== false && ctype_digit($decoded)) ? (int) $decoded : null;

render_header('Inquiry', $user);

if ($id === null) {
    echo '<div class="card"><h1>Inquiry not found</h1></div>';
    render_footer();
    exit;
}

// VULNERABLE (intentional): still NO ownership check -> IDOR. Base64-encode any other
// student's inquiry id and read their confidential ticket.
$res = q("SELECT i.*, u.full_name FROM inquiries i JOIN users u ON u.user_id = i.student_id WHERE i.inquiry_id = $id");
$inq = ($res instanceof mysqli_result) ? $res->fetch_assoc() : null;

if (!$inq) {
    echo '<div class="card"><h1>Inquiry not found</h1></div>';
    render_footer();
    exit;
}
?>
<div class="card">
  <!-- subject/message pass through weak_xss_filter (<script>-only) -> stored XSS surface -->
  <h1><?= weak_xss_filter($inq['subject']) ?></h1>
  <p class="muted">From <?= htmlspecialchars($inq['full_name']) ?>
     <?= $inq['is_confidential'] ? '&middot; <strong>CONFIDENTIAL</strong>' : '' ?></p>
  <p><?= weak_xss_filter($inq['message']) ?></p>
</div>
<div class="card">
  <h2>Replies</h2>
  <?php
  $rep = q("SELECT r.*, u.full_name FROM inquiry_replies r JOIN users u ON u.user_id = r.sender_id WHERE r.inquiry_id = $id ORDER BY replied_at");
  if ($rep instanceof mysqli_result) while ($x = $rep->fetch_assoc()): ?>
    <div class="reply"><strong><?= htmlspecialchars($x['full_name']) ?>:</strong> <?= weak_xss_filter($x['reply_text']) ?></div>
  <?php endwhile; ?>
</div>
<?php render_footer(); ?>
