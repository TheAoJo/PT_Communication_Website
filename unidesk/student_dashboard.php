<?php
require_once __DIR__ . '/includes/auth.php';
require_once __DIR__ . '/includes/layout.php';
$user = require_role('student');
$uid = (int) $user['user_id'];

$projects = q("SELECT * FROM project_submissions WHERE student_id = $uid ORDER BY submitted_at DESC");
$rows = [];
$total = 0; $graded = 0;
if ($projects instanceof mysqli_result) {
    while ($r = $projects->fetch_assoc()) {
        $rows[] = $r; $total++;
        if (!empty($r['grade'])) $graded++;
    }
}
$inq = q("SELECT COUNT(*) AS c FROM inquiries WHERE student_id = $uid AND status = 'open'");
$openInq = ($inq instanceof mysqli_result) ? (int) $inq->fetch_assoc()['c'] : 0;

render_header('Student Dashboard', $user);
?>
<h1>Welcome, <?= htmlspecialchars($user['full_name']) ?></h1>
<div class="kpis">
  <div class="kpi"><span class="num"><?= $total ?></span><span class="lbl">Projects Submitted</span></div>
  <div class="kpi"><span class="num"><?= $graded ?></span><span class="lbl">Graded</span></div>
  <div class="kpi"><span class="num"><?= $openInq ?></span><span class="lbl">Open Inquiries</span></div>
</div>
<div class="card">
  <div class="card-head"><h2>My Projects</h2><a class="btn" href="submit_project.php">+ Submit new project</a></div>
  <table>
    <tr><th>Title</th><th>Status</th><th>Grade</th><th>Feedback</th><th>File</th></tr>
    <?php foreach ($rows as $r): ?>
    <tr>
      <td><?= htmlspecialchars($r['project_title']) ?></td>
      <td><?= empty($r['grade']) ? 'Pending' : 'Graded' ?></td>
      <td><?= htmlspecialchars((string) $r['grade']) ?></td>
      <td><?= htmlspecialchars((string) $r['feedback']) ?></td>
      <td><a href="<?= htmlspecialchars($r['file_path']) ?>">download</a></td>
    </tr>
    <?php endforeach; ?>
  </table>
</div>
<?php render_footer(); ?>
