CREATE OR REPLACE FUNCTION round5(ts timestamp) RETURNS timestamp AS
$$
BEGIN
    RETURN date_trunc('hour', ts) + date_part('minute', ts)::int / 5 * interval '5 min';
END;
$$
LANGUAGE PLPGSQL;


SELECT
    cpu_number,
    id AS host_id,
    total_mem,
    RANK() OVER (
        PARTITION BY cpu_number
        ORDER BY total_mem DESC
    ) AS mem_rank
FROM host_info
ORDER BY cpu_number, total_mem DESC;


SELECT
    u.host_id,
    i.hostname AS host_name,
    round5(u."timestamp") AS "timestamp",
    AVG((i.total_mem - u.memory_free) * 100.0 / i.total_mem)::int
        AS avg_used_mem_percentage
FROM host_usage u
JOIN host_info i
    ON u.host_id = i.id
GROUP BY
    u.host_id,
    i.hostname,
    round5(u."timestamp")
ORDER BY
    u.host_id,
    round5(u."timestamp");


SELECT
    host_id,
    round5("timestamp") AS "timestamp",
    COUNT(*) AS num_data_points
FROM host_usage
GROUP BY
    host_id,
    round5("timestamp")
HAVING COUNT(*) < 3
ORDER BY
    host_id,
    round5("timestamp");
