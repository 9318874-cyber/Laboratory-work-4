CREATE TABLE user_accounts (
    account_id INTEGER PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE,
    CHECK (
        email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
    )
);

CREATE TABLE patients (
    patient_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL UNIQUE REFERENCES user_accounts (account_id)
    ON DELETE CASCADE,
    birth_date DATE NOT NULL,
    rehab_goal VARCHAR(255) NOT NULL,
    CHECK (birth_date < CURRENT_DATE)
);

CREATE TABLE therapists (
    therapist_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL UNIQUE REFERENCES user_accounts (account_id)
    ON DELETE CASCADE,
    specialization VARCHAR(100) NOT NULL,
    license_code VARCHAR(12) NOT NULL UNIQUE,
    CHECK (license_code ~ '^LIC-[0-9]{4,6}$')
);

CREATE TABLE gait_exercises (
    exercise_id INTEGER PRIMARY KEY,
    therapist_id INTEGER NOT NULL REFERENCES therapists (therapist_id)
    ON DELETE RESTRICT,
    exercise_code VARCHAR(10) NOT NULL UNIQUE,
    exercise_title VARCHAR(120) NOT NULL,
    difficulty_level VARCHAR(16) NOT NULL,
    target_duration_sec INTEGER NOT NULL,
    CHECK (exercise_code ~ '^EX-[0-9]{3}$'),
    CHECK (difficulty_level IN ('LOW', 'MEDIUM', 'HIGH')),
    CHECK (target_duration_sec BETWEEN 30 AND 3600)
);

CREATE TABLE position_calibrations (
    calibration_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES patients (patient_id)
    ON DELETE CASCADE,
    calibration_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    camera_distance_cm REAL NOT NULL,
    viewing_angle_deg REAL NOT NULL,
    calibration_status VARCHAR(16) NOT NULL,
    CHECK (camera_distance_cm BETWEEN 100.0 AND 500.0),
    CHECK (viewing_angle_deg BETWEEN 0.0 AND 90.0),
    CHECK (calibration_status IN ('VALID', 'PENDING', 'FAILED'))
);

CREATE TABLE exercise_sessions (
    session_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES patients (patient_id)
    ON DELETE CASCADE,
    exercise_id INTEGER NOT NULL REFERENCES gait_exercises (exercise_id)
    ON DELETE RESTRICT,
    calibration_id INTEGER NOT NULL
    REFERENCES position_calibrations (calibration_id) ON DELETE RESTRICT,
    session_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    actual_duration_sec INTEGER NOT NULL,
    safety_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
    overall_score REAL NOT NULL,
    CHECK (actual_duration_sec BETWEEN 1 AND 7200),
    CHECK (overall_score BETWEEN 0.0 AND 100.0)
);

CREATE TABLE posture_metrics (
    posture_metric_id INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES exercise_sessions (session_id)
    ON DELETE CASCADE,
    back_tilt_deg REAL NOT NULL,
    shoulder_skew_deg REAL NOT NULL,
    pelvis_stability REAL NOT NULL,
    CHECK (back_tilt_deg BETWEEN -45.0 AND 45.0),
    CHECK (shoulder_skew_deg BETWEEN -30.0 AND 30.0),
    CHECK (pelvis_stability BETWEEN 0.0 AND 100.0)
);

CREATE TABLE step_metrics (
    step_metric_id INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES exercise_sessions (session_id)
    ON DELETE CASCADE,
    step_phase VARCHAR(16) NOT NULL,
    step_length_cm REAL NOT NULL,
    step_cadence REAL NOT NULL,
    foot_trajectory_score REAL NOT NULL,
    CHECK (step_phase IN ('STANCE', 'SWING', 'DOUBLE_SUPPORT')),
    CHECK (step_length_cm BETWEEN 10.0 AND 150.0),
    CHECK (step_cadence BETWEEN 10.0 AND 200.0),
    CHECK (foot_trajectory_score BETWEEN 0.0 AND 100.0)
);

CREATE TABLE symmetry_metrics (
    symmetry_metric_id INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES exercise_sessions (session_id)
    ON DELETE CASCADE,
    left_right_ratio REAL NOT NULL,
    limp_index REAL NOT NULL,
    load_balance_pct REAL NOT NULL,
    CHECK (left_right_ratio BETWEEN 0.1 AND 5.0),
    CHECK (limp_index BETWEEN 0.0 AND 100.0),
    CHECK (load_balance_pct BETWEEN 0.0 AND 100.0)
);

CREATE TABLE technique_deviations (
    deviation_id INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES exercise_sessions (session_id)
    ON DELETE CASCADE,
    recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deviation_type VARCHAR(16) NOT NULL,
    deviation_value REAL NOT NULL,
    severity_level VARCHAR(16) NOT NULL,
    CHECK (deviation_type IN ('POSTURE', 'STEP', 'SYMMETRY')),
    CHECK (deviation_value >= 0.0),
    CHECK (severity_level IN ('LOW', 'MEDIUM', 'HIGH'))
);

CREATE TABLE correction_recommendations (
    recommendation_id INTEGER PRIMARY KEY,
    deviation_id INTEGER NOT NULL UNIQUE
    REFERENCES technique_deviations (deviation_id) ON DELETE CASCADE,
    recommendation_code VARCHAR(16) NOT NULL UNIQUE,
    recommendation_text VARCHAR(300) NOT NULL,
    feedback_delay_ms INTEGER NOT NULL,
    issued_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (recommendation_code ~ '^REC-[A-Z]{3}-[0-9]{3}$'),
    CHECK (feedback_delay_ms BETWEEN 1 AND 400)
);
