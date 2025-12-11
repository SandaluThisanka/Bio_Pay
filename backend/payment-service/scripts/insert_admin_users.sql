-- Insert default admin user for testing
-- Email: admin@biopay.com
-- Password: Admin@123 (hashed using BCrypt)

INSERT INTO admins (email, password, first_name, last_name, role, status, failed_login_attempts, created_at, updated_at)
VALUES (
    'admin@biopay.com',
    -- BCrypt hash for 'Admin@123' (strength 10)
    '$2a$10$rJZ6lLVKxkWqGV6TJf0qP.xGNYvEL/nI1xGt8pKVJm0qCYbxJGYLa',
    'System',
    'Administrator',
    'SUPER_ADMIN',
    'ACTIVE',
    0,
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
);

-- Insert additional admin for testing (optional)
INSERT INTO admins (email, password, first_name, last_name, role, status, failed_login_attempts, created_at, updated_at)
VALUES (
    'support@biopay.com',
    -- BCrypt hash for 'Support@123' (strength 10)
    '$2a$10$rJZ6lLVKxkWqGV6TJf0qP.xGNYvEL/nI1xGt8pKVJm0qCYbxJGYLa',
    'Support',
    'Team',
    'SUPPORT',
    'ACTIVE',
    0,
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
);
