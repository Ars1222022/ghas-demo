// ============================================
// VULNERABLE CODE - DEMO PURPOSES ONLY!
// DO NOT USE IN PRODUCTION!
// ============================================

// SQL Injection vulnerability
function getUser(username) {
    // DANGER: Direct string concatenation in SQL query
    const query = "SELECT * FROM users WHERE username = '" + username + "'";
    return database.execute(query);
}

// Command Injection vulnerability
function runCommand(userInput) {
    // DANGER: Direct execution of user input
    exec("ls -la " + userInput, (error, stdout, stderr) => {
        console.log(stdout);
    });
}

// Cross-Site Scripting (XSS) vulnerability
function displayUserInput(name) {
    // DANGER: Direct injection of unescaped user input into HTML
    document.getElementById('output').innerHTML = "Hello, " + name;
}

// Hardcoded secret (for Secret Scanning)
const API_KEY = "sk_live_51AbC1234567890xYzAbC1234567890";

// Insecure cookie (no HttpOnly flag)
app.get('/login', (req, res) => {
    res.cookie('session', 'abc123', { httpOnly: false });
});

// Insecure comparison (timing attack vulnerability)
function checkPassword(inputPassword, storedPassword) {
    // DANGER: Using direct comparison
    return inputPassword === storedPassword;
}
