const sql = require("mssql");
require("dotenv").config();

const config = {
  server: process.env.DB_SERVER,
  database: process.env.DB_DATABASE,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  options: {
    encrypt: true,
    trustServerCertificate: true,
    enableArithAbort: true,
  },
  pool: {
    max: 10,
    min: 0,
    idleTimeoutMillis: 30000,
  },
};

let pool = null;

async function getPool() {
  if (pool) {
    // If pool exists but is not connected and not connecting, try to reconnect
    if (!pool.connected && !pool.connecting) {
      console.log("⚠️ Pool not connected. Reconnecting...");
      try {
        await pool.close();
      } catch (e) {
        /* ignore close error */
      }
      pool = null;
    } else {
      return pool;
    }
  }

  if (!pool) {
    try {
      console.log("🔄 Connecting to MS SQL Server...");
      pool = await sql.connect(config);
      console.log("✅ Connected to MS SQL Server");
    } catch (err) {
      console.error("❌ Connection failed:", err);
      pool = null; // Reset pool on failure
      throw err;
    }
  }
  return pool;
}

async function closePool() {
  if (pool) {
    await pool.close();
    pool = null;
  }
}

module.exports = { getPool, closePool, sql };
