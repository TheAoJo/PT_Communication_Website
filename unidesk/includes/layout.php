<?php
// Shared page chrome: academic palette, top bar, role-based sidebar.

// VULNERABLE (intentional): naive SQL-injection "filter". Removes the word "or"
// and "--" line comments only. Bypassable with || and # (e.g. ' || 1=1#) and with
// UNION-based injection. A real fix is parameterized queries, not blacklisting.
function naive_sql_filter(?string $s): string {
    $s = (string) $s;
    $s = preg_replace('/\bor\b/i', '', $s);
    return str_replace('--', '', $s);
}

// VULNERABLE (intentional): naive stored-XSS "filter". Strips <script> tags only.
// Bypassable with event-handler vectors such as <img src=x onerror=...> or
// <svg onload=...>. A real fix is contextual output encoding + CSP.
function weak_xss_filter(?string $s): string {
    return preg_replace('#</?\s*script[^>]*>#i', '', (string) $s);
}

function render_header(string $title, ?array $user): void {
    $role = $user['role'] ?? null;
    echo '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">';
    echo '<meta name="viewport" content="width=device-width, initial-scale=1">';
    echo '<title>' . htmlspecialchars($title) . ' &middot; UniDesk</title>';
    echo '<link rel="stylesheet" href="assets/css/style.css">';
    echo '<script defer src="assets/js/validation.js"></script>';
    echo '</head><body>';
    echo '<header class="topbar"><span class="brand">UniDesk</span>';
    if ($user) {
        echo '<span class="who">' . htmlspecialchars($user['full_name']) . ' <em>(' . htmlspecialchars($role) . ')</em> &middot; <a href="logout.php">Logout</a></span>';
    }
    echo '</header><div class="shell">';
    if ($user) {
        echo '<nav class="sidebar"><ul>';
        if ($role === 'student') {
            echo '<li><a href="student_dashboard.php">Home</a></li>';
            echo '<li><a href="submit_project.php">Submit Project</a></li>';
            echo '<li><a href="inquiry_portal.php">Chair Inquiries</a></li>';
        } else {
            echo '<li><a href="chair_dashboard.php">Dashboard</a></li>';
        }
        echo '</ul></nav>';
    }
    echo '<main class="content">';
}

function render_footer(): void {
    echo '</main></div></body></html>';
}
