-- @operation: export
-- @entity: batch
-- @name: pcd: penalise DTS and score Atmos in Sonarr German matrix profiles
-- @exportedAt: 2026-11-29T00:00:00.000Z

-- --- BEGIN ( create custom_format "DTS (any)" )
insert into "custom_formats" ("name", "description") values ('DTS (any)', '');
update "custom_formats" set "description" = 'zuricos: any DTS variant in the release title (DTS, DTS-HD MA/HRA, DTS-ES, DTS:X), also when the title names TrueHD/Atmos too. The LG projector has no DTS licence, so Jellyfin transcodes the audio and copies the whole video into its transcode folder. German matrix profiles -7000 in Radarr and Sonarr: a DTS remux ranks below a DD+ WEB; the five Radarr DTS codec scores are 0.' where "name" = 'DTS (any)' and "description" = '';
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('DTS (any)', 'DTS', 'release_title', 'all', 0, 0);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('DTS (any)', 'DTS', 'Not DTS');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('DTS (any)', 'DTS-HD MA', 'release_title', 'all', 0, 0);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('DTS (any)', 'DTS-HD MA', 'DTS-HD MA');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('DTS (any)', 'DTS X', 'release_title', 'all', 0, 0);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('DTS (any)', 'DTS X', 'Not DTS X');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('DTS (any)', 'DTS-HD HRA', 'release_title', 'all', 0, 0);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('DTS (any)', 'DTS-HD HRA', 'DTS-HD HRA');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('DTS (any)', 'DTS-ES', 'release_title', 'all', 0, 0);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('DTS (any)', 'DTS-ES', 'DTS-ES');
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'DTS (any)', 'radarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'DTS (any)', 'sonarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'sonarr'
);
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 4500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 2500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 2000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 1500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 1250;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'TrueHD ATMOS', 'sonarr', 5000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'TrueHD ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'DD+ ATMOS', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'DD+ ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'ATMOS (undefined)', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'ATMOS (undefined)'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'DTS (any)', 'radarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'DTS (any)', 'sonarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'sonarr'
);
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 4500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 2500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 2000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 1500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 1250;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'TrueHD ATMOS', 'sonarr', 5000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'TrueHD ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'DD+ ATMOS', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'DD+ ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'ATMOS (undefined)', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'ATMOS (undefined)'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any + Remux [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'DTS (any)', 'radarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'DTS (any)', 'sonarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'sonarr'
);
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 4500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 2500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 2000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 1500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 1250;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'TrueHD ATMOS', 'sonarr', 5000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'TrueHD ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'DD+ ATMOS', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'DD+ ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'ATMOS (undefined)', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'ATMOS (undefined)'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any + Remux [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'DTS (any)', 'radarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'DTS (any)', 'sonarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'sonarr'
);
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 4500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 2500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 2000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 1500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 1250;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'TrueHD ATMOS', 'sonarr', 5000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'TrueHD ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'DD+ ATMOS', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'DD+ ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'ATMOS (undefined)', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'ATMOS (undefined)'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'DTS (any)', 'radarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'DTS (any)', 'sonarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'sonarr'
);
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 4500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 2500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 2000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 1500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 1250;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'TrueHD ATMOS', 'sonarr', 5000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'TrueHD ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'DD+ ATMOS', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'DD+ ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'ATMOS (undefined)', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'ATMOS (undefined)'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'DTS (any)', 'radarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'DTS (any)', 'sonarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'sonarr'
);
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 4500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 2500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 2000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 1500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 1250;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'TrueHD ATMOS', 'sonarr', 5000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'TrueHD ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'DD+ ATMOS', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'DD+ ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'ATMOS (undefined)', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'ATMOS (undefined)'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD + Remux [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'DTS (any)', 'radarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'DTS (any)', 'sonarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'sonarr'
);
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 4500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 2500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 2000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 1500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 1250;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'TrueHD ATMOS', 'sonarr', 5000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'TrueHD ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'DD+ ATMOS', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'DD+ ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'ATMOS (undefined)', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'ATMOS (undefined)'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD + Remux [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'DTS (any)', 'radarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'DTS (any)', 'sonarr', -7000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'DTS (any)'
    AND arr_type = 'sonarr'
);
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 4500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 2500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 2000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 1500;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 1250;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'TrueHD ATMOS', 'sonarr', 5000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'TrueHD ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'DD+ ATMOS', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'DD+ ATMOS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'ATMOS (undefined)', 'sonarr', 3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'ATMOS (undefined)'
    AND arr_type = 'sonarr'
);
-- --- END
