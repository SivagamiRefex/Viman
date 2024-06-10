const db = require("../services/db_service");
const table = "visitors";

const VisitorModel = {
    createVisitor: async (visitor) => {
        const [rows] = await db.query(`INSERT INTO ${table} SET ?`, visitor);
        return rows;
    },

    listVisitors: async (cond) => {
        const [rows] = await db.query(
            `SELECT * FROM ${table} WHERE ?? LIKE ? ORDER BY ?? ?? LIMIT ? OFFSET ?`,
            [cond.field, `%${cond.search}%`, cond.sort, cond.order, cond.dataLimit, cond.offset]
        );
        return rows;
    },

    getAllVisitorsWithDetails: async () => {
        try {
            const query = `
                SELECT visitors.*,
                
                host_master.emp_code AS host_emp_code,
                host_master.name AS host_name,
                host_master.email AS host_email,
                host_master.phone AS host_phone,
                host_master.department AS host_department,
                host_master.created_at AS host_created_at,
                host_master.updated_at AS host_updated_at,
        
                
                visitors_master.name AS visitor_name,
                visitors_master.email AS visitor_email,
                visitors_master.phone AS visitor_phone,
                visitors_master.photo AS visitor_photo,
                visitors_master.company_name AS visitor_company_name,
                visitors_master.company_location AS visitor_company_location,
                visitors_master.id_proof AS visitor_id_proof,
                visitors_master.aadhar_card AS visitor_aadhar_card,
                visitors_master.voter_id AS visitor_voter_id,
                visitors_master.pan_card AS visitor_pan_card,
                visitors_master.driving_license AS visitor_driving_license,
                visitors_master.others AS visitor_others,
                visitors_master.created_at AS visitor_created_at,
                visitors_master.updated_at AS visitor_updated_at,
                visitors_master.token AS visitor_token

                FROM visitors
                LEFT JOIN host_master ON visitors.host_id = host_master.host_id
                LEFT JOIN visitors_master ON visitors.visitor_id = visitors_master.visitor_id
            `;
            const [rows] = await db.query(query);
            return rows;
        } catch (error) {
            throw error;
        }
    },

    getVisitorsCountByCondition: async (cond) => {
        const [rows] = await db.query(
            `SELECT COUNT(id) AS totalData FROM ${table} WHERE ?? LIKE ? ORDER BY ?? ??`,
            [cond.field, `%${cond.search}%`, cond.sort, cond.order]
        );
        return rows;
    },

    getVisitorById: async (id) => {
        const [rows] = await db.query(
            `SELECT * FROM ${table} WHERE id = ?`,
            [id]
        );
        return rows;
    },

    getVisitorByCondition: async (cond) => {
        const [rows] = await db.query(
            `SELECT * FROM ${table} WHERE ${Object.keys(cond)
                .map(() => `?? = ?`)
                .join(" AND ")}`,
            ...Object.entries(cond).flat()
        );
        return rows;
    },

    updateVisitorById: async (id, update) => {
        const [rows] = await db.query(`UPDATE ${table} SET ? WHERE id = ?`, [
            update,
            id,
        ]);
        return rows;
    },

    updateVisitorByCondition: async (cond, update) => {
        const [rows] = await db.query(
            `UPDATE ${table} SET ? WHERE ${Object.keys(cond)
                .map(() => `?? = ?`)
                .join(" AND ")}`,
            [update, ...Object.entries(cond).flat()]
        );
        return rows;
    },

    deleteVisitorById: async (id) => {
        const [rows] = await db.query(`DELETE FROM ${table} WHERE id = ?`, [id]);
        return rows;
    },

    deleteVisitorByCondition: async (cond) => {
        const [rows] = await db.query(
            `DELETE FROM ${table} WHERE ${Object.keys(cond)
                .map(() => `?? = ?`)
                .join(" AND ")}`,
            ...Object.entries(cond).flat()
        );
        return rows;
    },
};

module.exports = VisitorModel;
