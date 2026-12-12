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
    // VULNERABLE (intentional): NO server-side extension/MIME check. Original filename kept.
    $name = basename($_FILES['file']['name']);
    if (move_uploaded_file($_FILES['file']['tmp_name'], $dir . $name)) {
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
