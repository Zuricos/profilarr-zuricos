-- @operation: export
-- @entity: batch
-- @name: pcd: penalise releases without an audio codec in the title
-- @exportedAt: 2026-11-30T00:00:00.000Z

-- --- BEGIN ( create regular_expression "Other Audio Codec (zuricos)" )
INSERT INTO regular_expressions (name, pattern, regex101_id, description) VALUES ('Other Audio Codec (zuricos)', '\b(MP3|MP2|Opus|Vorbis)\b', NULL, 'zuricos: audio codecs not covered by the TRaSH audio formats');
-- --- END

-- --- BEGIN ( create custom_format "Audio codec unknown" )
insert into "custom_formats" ("name", "description") values ('Audio codec unknown', '');
update "custom_formats" set "description" = 'zuricos: the release title names no audio codec (TrueHD, Atmos, DTS family, DD+, DD, AAC, FLAC, PCM, MP3/MP2/Opus/Vorbis). German matrix profiles -3000 in Radarr and Sonarr. Grab-time guard for the DTS (any) penalty: German remux titles often omit the codec, so a hidden-DTS release looked like an upgrade of an existing DTS file and was downloaded, then rejected at import. Imported files are named with their real codec, so this format does not apply to them.' where "name" = 'Audio codec unknown' and "description" = '';
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No TrueHD', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No TrueHD', 'Not TrueHD');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No Atmos', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No Atmos', 'ATMOS (3)');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No DTS', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No DTS', 'Not DTS');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No DTS-HD MA', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No DTS-HD MA', 'DTS-HD MA');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No DTS X', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No DTS X', 'Not DTS X');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No DTS-HD HRA/ES', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No DTS-HD HRA/ES', 'Not DTS-HD HRA/ES');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No DD+', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No DD+', 'Not Dolby Digital Plus');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No DD', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No DD', 'Not Basic Dolby Digital');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No AAC', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No AAC', 'AAC');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No FLAC', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No FLAC', 'Not FLAC');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No PCM', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No PCM', 'Not PCM');
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Audio codec unknown', 'No other codec', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Audio codec unknown', 'No other codec', 'Other Audio Codec (zuricos)');
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'Audio codec unknown', 'radarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'Audio codec unknown', 'sonarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'Audio codec unknown', 'radarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'Audio codec unknown', 'sonarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any + Remux [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'Audio codec unknown', 'radarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'Audio codec unknown', 'sonarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any + Remux [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'Audio codec unknown', 'radarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'Audio codec unknown', 'sonarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'Audio codec unknown', 'radarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'Audio codec unknown', 'sonarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'Audio codec unknown', 'radarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'Audio codec unknown', 'sonarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD + Remux [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'Audio codec unknown', 'radarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'Audio codec unknown', 'sonarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD + Remux [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'Audio codec unknown', 'radarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'Audio codec unknown', 'sonarr', -3000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'Audio codec unknown'
    AND arr_type = 'sonarr'
);
-- --- END
