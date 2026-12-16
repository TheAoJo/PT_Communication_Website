<?php
require_once __DIR__ . '/includes/auth.php';
require_once __DIR__ . '/includes/layout.php';
$user = require_role('student');
$uid = (int) $user['user_id'];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $subject = db()->real_escape_string($_POST['subject'] ?? '');
    $message = db()->real_escape_string($_POST['message'] ?? '');
    $conf = (isset($_POST['confidential']) && $_POST['confidential']) ? 1 : 0;
    q("INSERT INTO inquiries (student_id, subject, message, is_confidential) VALUES ($uid, '$subject', '$message', $conf)");
}

$list = q("SELECT * FROM inquiries WHERE student_id = $uid ORDER BY created_at DESC");

render_header('Chair Inquiries', $user);
?>
<h1>Chair Inquiries</h1>
<div class="two-col">
  <form class="card" method="post" action="inquiry_portal.php">
    <h2>New inquiry</h2>
    <label>Subject</label><input name="subject" required>
    <label>Category</label>
    <select name="category">
      <option>Exam deferral</option>
      <option>Course equivalence</option>
      <option>Academic complaint</option>
    </select>
    <label>Message</label><textarea name="message" required></textarea>
    <label><input type="checkbox" name="confidential" value="1" style="width:auto"> Confidential</label>
    <button type="submit">Send</button>
  </form>
  <div class="card">
    <h2>My inquiries</h2>
    <?php if ($list instanceof mysqli_result) while ($r = $list->fetch_assoc()): ?>
      <div class="inq">
        <!-- VULNERABLE (intentional): subject passed through a naive <script>-only filter
             (weak_xss_filter) -> stored XSS via event-handler vectors. Inquiry id is
             base64-encoded in ?ref= (obscurity, not access control -> still IDOR). -->
        <a href="view_inquiry.php?ref=<?= base64_encode((string) (int) $r['inquiry_id']) ?>"><?= weak_xss_filter($r['subject']) ?></a>
        <span class="status"><?= htmlspecialchars($r['status']) ?></span>
      </div>
    <?php endwhile; ?>
  </div>
</div>
<?php render_footer(); ?>
