// Client-side upload validation ONLY. The server does not re-check (intentional).
// This check is trivially bypassable (disable JS, or use a proxy / curl).
document.addEventListener('submit', function (e) {
  var input = e.target.querySelector('input[type="file"]');
  if (!input || !input.files || !input.files.length) return;
  var name = input.files[0].name.toLowerCase();
  if (!/\.(pdf|zip|docx)$/.test(name)) {
    e.preventDefault();
    alert('Only .pdf, .zip, or .docx files are allowed.');
  }
});
