-- nexdev_itemwhitelist - database install
-- Auto-created / auto-migrated on first start; you can also import this manually.

CREATE TABLE IF NOT EXISTS `nexdev_whitelist` (
    `id`           INT(11)     NOT NULL AUTO_INCREMENT,
    `type`         ENUM('item','weapon') NOT NULL,
    `name`         VARCHAR(64) NOT NULL,
    `scope`        ENUM('job','identifier','discord') NOT NULL,
    `scope_value`  VARCHAR(128) NOT NULL,
    `added_by`     VARCHAR(64) DEFAULT NULL,
    `added_at`     TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `unique_entry` (`type`, `name`, `scope`, `scope_value`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
