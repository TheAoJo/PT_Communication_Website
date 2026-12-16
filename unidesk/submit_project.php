<?php
require_once __DIR__ . '/includes/auth.php';
require_once __DIR__ . '/includes/layout.php';
$user = require_role('student');
$uid = (int) $user['user_id'];

$msg = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_FILES['file'])) {
    $title = $_POST['title'] ?? 'Untitled';
    $prof  = (int) ($_POST['professor_id'] ?? 0);
    $dir = __DIR__ . '/uploads/projects/';
    if (!is_dir($dir)) { @mkdir($dir, 0777, true); }
    $name  = basename($_FILES['file']['name']);
    $ext   = strtolower(pathinfo($name, PATHINFO_EXTENSION));
    $ctype = $_FILES['file']['type'] ?? '';
    // VULNERABLE (intentional): extension BLACKLIST + a client-supplied Content-Type
    // allowlist are the only checks. Bypass: ".phtml" is not blacklisted and still
    // executes as PHP, and Content-Type is client-controlled (spoof application/pdf).
    // Real fix: extension allowlist, verify real MIME, store outside the webroot, no exec.
    $blocked_ext  = ['php', 'php3', 'php4', 'php5', 'php7', 'phps', 'phar'];
    $allowed_type = ['application/pdf', 'image/png', 'image/jpeg'];
    if (in_array($ext, $blocked_ext, true)) {
        $msg = 'Upload rejected: that file type is not allowed.';
    } elseif (!in_array($ctype, $allowed_type, true)) {
        $msg = 'Upload rejected: only PDF or image files are accepted.';
    } elseif (move_uploaded_file($_FILES['file']['tmp_name'], $dir . $name)) {
        $rel = 'uploads/projects/' . $name;
        $t = db()->real_escape_string($title);
        $r = db()->real_escape_string($rel);
        q("INSERT INTO project_submissions (student_id, professor_id, project_title, file_path) VALUES ($uid, $prof, '$t', '$r')");
        $msg = 'Uploaded: ' . htmlspecialchars($name);
    } else {
        $msg = 'Upload failed.';
    }
}

$profs = q("SELECT user_id, full_name FROM users WHERE role = 'professor'");
$mine  = q("SELECT * FROM project_submissions WHERE student_id = $uid ORDER BY submitted_at DESC");

render_header('Submit Project', $user);
?>
<h1>Submit a Project</h1>
<?php if ($msg): ?><div class="alert ok"><?= $msg ?></div><?php endif; ?>
<form class="card" method="post" action="submit_project.php" enctype="multipart/form-data">
  <label>Project title</label><input name="title" required>
  <label>Supervising professor</label>
  <select name="professor_id">
    <?php if ($profs instanceof mysqli_result) while ($p = $profs->fetch_assoc()): ?>
      <option value="<?= (int) $p['user_id'] ?>"><?= htmlspecialchars($p['full_name']) ?></option>
    <?php endwhile; ?>
  </select>
  <label>Short description</label><textarea name="desc"></textarea>
  <label>Project file</label><input type="file" name="file" required>
  <button type="submit">Upload</button>
</form>
<div class="card">
  <h2>My uploads</h2>
  <table>
    <tr><th>Title</th><th>File</th><th>Grade</th></tr>
    <?php if ($mine instanceof mysqli_result) while ($r = $mine->fetch_assoc()): ?>
      <tr>
        <td><?= htmlspecialchars($r['project_title']) ?></td>
        <td><a href="<?= htmlspecialchars($r['file_path']) ?>"><?= htmlspecialchars(basename($r['file_path'])) ?></a></td>
        <td><?= htmlspecialchars((string) $r['grade']) ?></td>
      </tr>
    <?php endwhile; ?>
  </table>
</div>
<?php render_footer(); ?>
