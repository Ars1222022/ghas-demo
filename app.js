// ============================================
// VULNERABLE CODE - DEMO PURPOSES ONLY!
// DO NOT USE IN PRODUCTION!
// ============================================

// ---------- REQUIRED IMPORTS FOR CODEQL ----------
const { exec } = require('child_process');

// Mock database for SQL Injection demo
const database = {
    execute: (query) => {
        console.log(`Executing: ${query}`);
        return { rows: [] };
    }
};

// Mock Express app for cookie demo
const app = {
    get: (path, callback) => {
        console.log(`Route: ${path}`);
        const req = {};
        const res = {
            cookie: (name, value, options) => {
                console.log(`Cookie: ${name}=${value}, options:`, options);
            }
        };
        callback(req, res);
    }
};

// Mock DOM for XSS demo
const document = {
    getElementById: (id) => ({
        innerHTML: ''
    })
};

// ---------- VULNERABLE CODE ----------

// SQL Injection vulnerability
function getUser(username) {
    const query = "SELECT * FROM users WHERE username = '" + username + "'";
    return database.execute(query);
}

// Command Injection vulnerability
function runCommand(userInput) {
    exec("ls -la " + userInput, (error, stdout, stderr) => {
        console.log(stdout);
    });
}

// Cross-Site Scripting (XSS) vulnerability
function displayUserInput(name) {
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
    return inputPassword === storedPassword;
}

// ---------- CALL FUNCTIONS TO TRIGGER CODEQL ----------
getUser("admin' OR '1'='1");
runCommand("; rm -rf /");
displayUserInput("<script>alert('XSS')</script>");
checkPassword("password123", "admin123");
