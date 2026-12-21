-- CRM Servicio - propuesta cambios10.
-- Reglas funcionales: specs/spec_user_tasks.md

CREATE TABLE IF NOT EXISTS `SYS_USER_TASKS` (
    `TASK_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
    `ASSIGNED_TO_USERS_ID` bigint(20) UNSIGNED NOT NULL,
    `BRANCH_ID` bigint(20) UNSIGNED DEFAULT NULL,
    `CREATOR_TYPE` varchar(16) NOT NULL DEFAULT 'SYSTEM',
    `CREATOR_COMPONENT` varchar(80) NOT NULL DEFAULT 'CRM',
    `CREATOR_EVENT` varchar(100) NOT NULL,
    `CREATOR_REQUEST_ID` char(36) DEFAULT NULL,
    `TASK_REQUEST_ID` char(36) NOT NULL,
    `TASK_TYPE` varchar(80) NOT NULL,
    `TASK_TITLE` varchar(180) NOT NULL,
    `TASK_DESCRIPTION` text DEFAULT NULL,
    `TASK_STATUS` varchar(20) NOT NULL DEFAULT 'PENDING',
    `TASK_PRIORITY` tinyint(3) UNSIGNED NOT NULL DEFAULT 3,
    `REFERENCE_TYPE` varchar(80) DEFAULT NULL,
    `REFERENCE_ID` bigint(20) UNSIGNED DEFAULT NULL,
    `DUE_AT` datetime(6) DEFAULT NULL,
    `STARTED_AT` datetime(6) DEFAULT NULL,
    `COMPLETED_AT` datetime(6) DEFAULT NULL,
    `CANCELLED_AT` datetime(6) DEFAULT NULL,
    `TASK_DATA` longtext DEFAULT NULL,
    `CREATED_BY_USERS_ID` bigint(20) UNSIGNED DEFAULT NULL,
    `CREATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6),
    `UPDATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6),
    PRIMARY KEY (`TASK_ID`),
    UNIQUE KEY `uq_sys_user_tasks_request` (`TASK_REQUEST_ID`),
    KEY `idx_sys_user_tasks_assigned_status` (
        `ASSIGNED_TO_USERS_ID`,
        `TASK_STATUS`,
        `DUE_AT`
    ),
    KEY `idx_sys_user_tasks_branch_status` (
        `BRANCH_ID`,
        `TASK_STATUS`,
        `DUE_AT`
    ),
    KEY `idx_sys_user_tasks_creator` (
        `CREATOR_TYPE`,
        `CREATOR_COMPONENT`,
        `CREATOR_EVENT`
    ),
    KEY `idx_sys_user_tasks_reference` (
        `REFERENCE_TYPE`,
        `REFERENCE_ID`
    ),
    KEY `idx_sys_user_tasks_created_by` (`CREATED_BY_USERS_ID`),
    CONSTRAINT `fk_sys_user_tasks_assigned_user`
        FOREIGN KEY (`ASSIGNED_TO_USERS_ID`)
        REFERENCES `SYS_USERS` (`USERS_ID`)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    CONSTRAINT `fk_sys_user_tasks_branch`
        FOREIGN KEY (`BRANCH_ID`)
        REFERENCES `GLO_BRANCHS` (`BRANCH_ID`)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    CONSTRAINT `fk_sys_user_tasks_created_by`
        FOREIGN KEY (`CREATED_BY_USERS_ID`)
        REFERENCES `SYS_USERS` (`USERS_ID`)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

CREATE TABLE IF NOT EXISTS `SYS_USER_TASK_EMAILS` (
    `TASK_EMAIL_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
    `TASK_ID` bigint(20) UNSIGNED NOT NULL,
    `EMAIL_LOG_RECORD_ID` bigint(20) UNSIGNED DEFAULT NULL,
    `EMAIL_REQUEST_ID` char(36) NOT NULL,
    `RECIPIENT_EMAIL` varchar(150) NOT NULL,
    `EMAIL_STATUS` varchar(20) NOT NULL DEFAULT 'PENDING',
    `EMAIL_ATTEMPTS` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
    `EMAIL_LAST_ERROR` varchar(255) DEFAULT NULL,
    `EMAIL_NEXT_ATTEMPT_AT` datetime(6) DEFAULT NULL,
    `EMAIL_SENT_AT` datetime(6) DEFAULT NULL,
    `CREATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6),
    `UPDATED_AT` datetime(6) NOT NULL DEFAULT current_timestamp(6),
    PRIMARY KEY (`TASK_EMAIL_ID`),
    UNIQUE KEY `uq_sys_user_task_email_request` (`EMAIL_REQUEST_ID`),
    KEY `idx_sys_user_task_emails_task_status` (`TASK_ID`, `EMAIL_STATUS`),
    KEY `idx_sys_user_task_emails_retry` (
        `EMAIL_STATUS`,
        `EMAIL_NEXT_ATTEMPT_AT`
    ),
    KEY `idx_sys_user_task_emails_log` (`EMAIL_LOG_RECORD_ID`),
    CONSTRAINT `fk_sys_user_task_emails_task`
        FOREIGN KEY (`TASK_ID`)
        REFERENCES `SYS_USER_TASKS` (`TASK_ID`)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,
    CONSTRAINT `fk_sys_user_task_emails_log`
        FOREIGN KEY (`EMAIL_LOG_RECORD_ID`)
        REFERENCES `SYS_EMAILS_LOG` (`EM_LOG_RECORD_ID`)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

