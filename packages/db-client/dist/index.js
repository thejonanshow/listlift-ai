"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.getClient = exports.query = void 0;
const pg_1 = require("pg");
const pool = new pg_1.Pool({
    user: process.env.DB_USER,
    host: process.env.DB_HOST,
    database: process.env.DB_NAME,
    password: process.env.DB_PASSWORD,
    port: parseInt(process.env.DB_PORT || '5432'),
});
const query = async (text, params = []) => {
    const result = await pool.query(text, params);
    return result.rows;
};
exports.query = query;
const getClient = () => pool;
exports.getClient = getClient;
//# sourceMappingURL=index.js.map