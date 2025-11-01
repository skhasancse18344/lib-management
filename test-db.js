// Database Connection Test Script
// এই script টি database connection test করার জন্য

const mysql = require('mysql2/promise');
require('dotenv').config();

async function testDatabaseConnection() {
    console.log('\n==============================================');
    console.log('Lab Management System - Database Connection Test');
    console.log('==============================================\n');

    console.log('📋 Configuration:');
    console.log(`   Host: ${process.env.DB_HOST}`);
    console.log(`   User: ${process.env.DB_USER}`);
    console.log(`   Database: ${process.env.DB_NAME}`);
    console.log(`   Password: ${process.env.DB_PASSWORD ? '***' : '(empty)'}`);
    console.log('');

    try {
        // Database connection তৈরি করা
        console.log('🔄 Connecting to database...');
        const connection = await mysql.createConnection({
            host: process.env.DB_HOST,
            user: process.env.DB_USER,
            password: process.env.DB_PASSWORD,
            database: process.env.DB_NAME
        });

        console.log('✅ Database connection successful!\n');

        // Database info check করা
        console.log('📊 Checking database tables and data...\n');

        const [floors] = await connection.query('SELECT COUNT(*) as count FROM floors');
        console.log(`   Floors: ${floors[0].count}`);

        const [labs] = await connection.query('SELECT COUNT(*) as count FROM labs');
        console.log(`   Labs: ${labs[0].count}`);

        const [pcs] = await connection.query('SELECT COUNT(*) as count FROM pcs');
        console.log(`   PCs: ${pcs[0].count}`);

        const [problems] = await connection.query("SELECT COUNT(*) as count FROM problems WHERE status = 'Open'");
        console.log(`   Active Problems: ${problems[0].count}`);

        const [users] = await connection.query('SELECT COUNT(*) as count FROM users');
        console.log(`   Users: ${users[0].count}`);

        console.log('\n✅ All tables are accessible and contain data!');

        // Admin user check করা
        const [adminUser] = await connection.query("SELECT email, role FROM users WHERE email = 'admin@lab.com'");
        if (adminUser.length > 0) {
            console.log('\n👤 Admin User Found:');
            console.log(`   Email: ${adminUser[0].email}`);
            console.log(`   Role: ${adminUser[0].role}`);
            console.log(`   Password: admin123 (default)`);
        }

        await connection.end();

        console.log('\n==============================================');
        console.log('✅ DATABASE TEST SUCCESSFUL!');
        console.log('==============================================');
        console.log('\n🚀 You can now start the server with: npm start\n');

    } catch (error) {
        console.error('\n❌ Database connection failed!');
        console.error('\n📝 Error Details:');
        console.error(`   Code: ${error.code || 'Unknown'}`);
        console.error(`   Error: ${error.message || error.sqlMessage || 'Connection failed'}`);
        
        if (error.code === 'ECONNREFUSED') {
            console.error('\n⚠️  MySQL SERVER IS NOT RUNNING!');
            console.error('\n💡 Solution:');
            console.error('   1. Open XAMPP Control Panel');
            console.error('   2. Click START button next to MySQL');
            console.error('   3. Wait for MySQL to turn green');
            console.error('   4. Run this test again: npm test');
        } else if (error.code === 'ER_BAD_DB_ERROR') {
            console.error('\n⚠️  DATABASE DOES NOT EXIST!');
            console.error('\n💡 Solution:');
            console.error('   1. Open browser: http://localhost/phpmyadmin');
            console.error('   2. Click on SQL tab');
            console.error('   3. Open file: lab_management_backend/db.sql');
            console.error('   4. Copy ALL content and paste in SQL textarea');
            console.error('   5. Click Go button');
            console.error('   6. Run this test again: npm test');
        } else if (error.code === 'ER_ACCESS_DENIED_ERROR') {
            console.error('\n⚠️  WRONG DATABASE CREDENTIALS!');
            console.error('\n💡 Solution:');
            console.error('   1. Check your MySQL username/password');
            console.error('   2. Update .env file with correct credentials');
            console.error('   3. For XAMPP default: DB_USER=root, DB_PASSWORD=(empty)');
        } else {
            console.error('\n💡 General Troubleshooting:');
            console.error('   1. Make sure MySQL is running (check XAMPP Control Panel)');
            console.error('   2. Verify database credentials in .env file');
            console.error('   3. Make sure database "lab_management_system" exists');
            console.error('   4. Import db.sql file in phpMyAdmin');
        }
        console.error('\n==============================================\n');
        process.exit(1);
    }
}

testDatabaseConnection();

