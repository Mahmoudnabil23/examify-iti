const { getPool, sql } = require("./connection");

/**
 * Execute a stored procedure with parameters
 * @param {string} spName - Stored procedure name
 * @param {Object} params - Parameters as key-value pairs with type info
 * @returns {Promise<Object>} - Result recordsets
 */
async function executeSP(spName, params = {}) {
  const pool = await getPool();
  const request = pool.request();

  // Add input parameters
  for (const [key, value] of Object.entries(params)) {
    if (value && value.type) {
      // Parameter with explicit type
      if (value.output) {
        request.output(key, value.type, value.value);
      } else {
        request.input(key, value.type, value.value);
      }
    } else {
      // Auto-detect type
      request.input(key, value);
    }
  }

  try {
    console.log(`Executing SP: ${spName}`);
    const result = await request.execute(spName);
    // console.log(`SP ${spName} executed successfully`);
    return result;
  } catch (err) {
    console.error(`Error executing SP ${spName}:`, err);
    throw err;
  }
}

/**
 * Execute a stored procedure with table-valued parameter
 * @param {string} spName - Stored procedure name
 * @param {Object} params - Regular parameters
 * @param {Object} tvp - Table-valued parameter { name, typeName, columns, rows }
 * @returns {Promise<Object>} - Result recordsets
 */
async function executeSPWithTVP(spName, params = {}, tvp = null) {
  const pool = await getPool();
  const request = pool.request();

  // Add regular parameters
  for (const [key, value] of Object.entries(params)) {
    if (value && value.type) {
      if (value.output) {
        request.output(key, value.type, value.value);
      } else {
        request.input(key, value.type, value.value);
      }
    } else {
      request.input(key, value);
    }
  }

  // Add table-valued parameter if provided
  if (tvp) {
    const table = new sql.Table(tvp.typeName);

    // Add columns
    for (const col of tvp.columns) {
      table.columns.add(col.name, col.type, col.options || {});
    }

    // Add rows
    for (const row of tvp.rows) {
      table.rows.add(...row);
    }

    request.input(tvp.name, table);
  }

  const result = await request.execute(spName);
  return result;
}

/**
 * Execute a simple SQL query
 * @param {string} query - SQL query string
 * @returns {Promise<Object>} - Result recordsets
 */
async function executeQuery(query) {
  const pool = await getPool();
  const result = await pool.request().query(query);
  return result;
}

module.exports = { executeSP, executeSPWithTVP, executeQuery, sql };
