-- ████████████████████████████████████████████████████████████████████████████████
-- █ ZWEAZELNEWS - JOB SETUP FOR ESX
-- █ Run this SQL in your database to create the reporter job
-- ████████████████████████████████████████████████████████████████████████████████

-- Insert the job
INSERT INTO `jobs` (`name`, `label`) VALUES
('reporter', 'Weazel News')
ON DUPLICATE KEY UPDATE `label` = 'Weazel News';

-- Insert job grades
INSERT INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`, `skin_male`, `skin_female`) VALUES
('reporter', 0, 'freelance', 'Journaliste Freelance', 200, '{}', '{}'),
('reporter', 1, 'reporter', 'Reporter', 400, '{}', '{}'),
('reporter', 2, 'senior', 'Reporter Senior', 600, '{}', '{}'),
('reporter', 3, 'chief', 'Rédacteur en Chef', 800, '{}', '{}'),
('reporter', 4, 'boss', 'Directeur Weazel News', 1000, '{}', '{}')
ON DUPLICATE KEY UPDATE
    `label` = VALUES(`label`),
    `salary` = VALUES(`salary`);

-- ████████████████████████████████████████████████████████████████████████████████
-- █ NOTES:
-- █ - This will create the 'reporter' job with 5 grades
-- █ - Adjust salaries as needed for your server economy
-- █ - You can customize skin_male and skin_female if needed
-- █ - To give a player the reporter job, use: /setjob [id] reporter [grade]
-- ████████████████████████████████████████████████████████████████████████████████
