<?php
require_once __DIR__ . '/includes/auth.php';
require_once __DIR__ . '/includes/layout.php';
$user = require_login();
if (!in_array($user['role'], ['professor', 'chair'], true)) {
    header('Location: login.php');
    exit;
}

$notice = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = $_POST['action'] ?? '';
    if ($action === 'grade') {
        $sid = (int) ($_POST['submission_id'] ?? 0);
        $g = db()->real_escape_string($_POST['grade'] ?? '');
        $f = db()->real_escape_string($_POST['feedback'] ?? '');
        q("UPDATE project_submissions SET grade = '$g', feedback = '$f' WHERE submission_id = $sid");
        $notice = 'Grade saved.';
    } elseif ($action === 'reply') {
        $iid = (int) ($_POST['inquiry_id'] ?? 0);
        $sender = (int) $user['user_id'];
        $rt = db()->real_escape_string($_POST['reply_text'] ?? '');
        q("INSERT INTO inquiry_replies (inquiry_id, sender_id, reply_text) VALUES ($iid, $sender, '$rt')");
        q("UPDATE inquiries SET status = 'answered' WHERE inquiry_id = $iid");
        $notice = 'Reply sent.';
    } elseif ($action === 'srvcheck' && $user['role'] === 'chair') {
        // VULNERABLE (intentional): command injection with a blacklist of some shell
        // metacharacters. It misses newline, so `127.0.0.1` + newline + `id` still runs
        // a second command. Real fix: no shell; pass args safely / validate as an IP/host.
        $host = $_POST['host'] ?? '';
        if (preg_match('/[;&|$()`]/', $host)) {
            $notice = '<pre>Blocked: invalid characters in host.</pre>';
        } else {
            $notice = '<pre>' . shell_exec('ping -c 1 ' . $host) . '</pre>';
        }
    }
}

render_header('Dashboard', $user);
$subs = q("SELECT ps.*, u.full_name FROM project_submissions ps JOIN users u ON u.user_id = ps.student_id ORDER BY ps.submitted_at DESC");
$inqs = q("SELECT i.*, u.full_name FROM inquiries i JOIN users u ON u.user_id = i.student_id ORDER BY i.created_at DESC");
?>
<h1>Staff Dashboard</h1>
<?php if ($notice): ?><div class="alert ok"><?= $notice ?></div><?php endif; ?>

<div class="card">
  <h2>Submissions</h2>
  <table>
    <tr><th>Student</th><th>Title</th><th>Grade</th><th>Grade it</th></tr>
    <?php if ($subs instanceof mysqli_result) while ($s = $subs->fetch_assoc()): ?>
    <tr>
      <td><?= htmlspecialchars($s['full_name']) ?></td>
      <td><?= htmlspecialchars($s['project_title']) ?></td>
      <td><?= htmlspecialchars((string) $s['grade']) ?></td>
      <td>
        <form method="post" class="inline">
          <input type="hidden" name="action" value="grade">
          <input type="hidden" name="submission_id" value="<?= (int) $s['submission_id'] ?>">
          <input name="grade" size="3" placeholder="A">
          <input name="feedback" placeholder="feedback">
          <button>Save</button>
        </form>
      </td>
    </tr>
    <?php endwhile; ?>
  </table>
</div>

<div class="card">
  <h2>Inquiries</h2>
  <?php if ($inqs instanceof mysqli_result) while ($i = $inqs->fetch_assoc()): ?>
  <div class="inq">
    <!-- VULNERABLE (intentional): subject/message pass through weak_xss_filter
         (<script>-only) -> stored XSS via event handlers, fires in the staff view -->
    <strong><?= weak_xss_filter($i['subject']) ?></strong> &mdash; <?= weak_xss_filter($i['message']) ?>
    <span class="status"><?= htmlspecialchars($i['status']) ?><?= $i['is_confidential'] ? ' · confidential' : '' ?></span>
    <form method="post" class="inline">
      <input type="hidden" name="action" value="reply">
      <input type="hidden" name="inquiry_id" value="<?= (int) $i['inquiry_id'] ?>">
      <input name="reply_text" placeholder="reply">
      <button>Reply</button>
    </form>
  </div>
  <?php endwhile; ?>
</div>

<?php if ($user['role'] === 'chair'): ?>
<div class="card">
  <h2>System Tools (Chair only)</h2>
  <form method="post" class="inline">
    <input type="hidden" name="action" value="srvcheck">
    <label style="margin:0">Server connectivity check (host):</label>
    <input name="host" value="127.0.0.1">
    <button>Check</button>
  </form>
</div>
<?php endif; ?>
<?php render_footer(); ?>
