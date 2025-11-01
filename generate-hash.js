// Password Hash Generator for Lab Management System
// এই script টি admin password এর bcrypt hash generate করার জন্য

const bcrypt = require('bcryptjs');

// Password যেটার hash generate করতে চান
const password = 'admin123';

// Hash generate করা
const hash = bcrypt.hashSync(password, 10);

console.log('\n==============================================');
console.log('Lab Management System - Password Hash Generator');
console.log('==============================================\n');
console.log('Password:', password);
console.log('Generated Hash:', hash);
console.log('\n==============================================');
console.log('Database update query:');
console.log('==============================================\n');
console.log(`UPDATE users SET password_hash = '${hash}' WHERE email = 'admin@lab.com';`);
console.log('\n');

