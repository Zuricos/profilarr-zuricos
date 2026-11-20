-- @operation: export
-- @entity: batch
-- @name: pcd: restore surround preference in German matrix profiles
-- @exportedAt: 2026-11-20T16:01:41.192Z
-- @opIds: 4605, 4606, 4607, 4608, 4609, 4610, 4611, 4612, 4613, 4614, 4615, 4616, 4617, 4618, 4619, 4620, 4621, 4622, 4623, 4624, 4625, 4626

-- --- BEGIN op 4605 ( create custom_format "German Surround Audio (Sonarr)" )
insert into "custom_formats" ("name", "description") values ('German Surround Audio (Sonarr)', '');
-- --- END op 4605

-- --- BEGIN op 4606 ( update custom_format "German Surround Audio (Sonarr)" )
update "custom_formats" set "description" = 'zuricos: German must be present and the release title or local filename must explicitly identify 5.0/5.1, 6.0/6.1 or 7.0/7.1/8.0/8.1 audio. Sonarr +1500: known surround beats the observed +200 WEB/Scene group-tier difference. WEB and Blu-ray stay merged; existing Sonarr codec scores stay unchanged. Unknown channels are neutral. Does not associate channels/codecs with a specific language; a surround tag on another track can match.' where "name" = 'German Surround Audio (Sonarr)' and "description" = '';
-- --- END op 4606

-- --- BEGIN op 4607 ( update custom_format "German Surround Audio (Sonarr)" )
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('German Surround Audio (Sonarr)', 'German present', 'language', 'sonarr', 0, 1);

INSERT INTO condition_languages (custom_format_name, condition_name, language_name, except_language) VALUES ('German Surround Audio (Sonarr)', 'German present', 'German', 0);
-- --- END op 4607

-- --- BEGIN op 4608 ( update custom_format "German Surround Audio (Sonarr)" )
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('German Surround Audio (Sonarr)', '5.1 channels', 'release_title', 'sonarr', 0, 0);

INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('German Surround Audio (Sonarr)', '5.1 channels', '5.1 Surround');
-- --- END op 4608

-- --- BEGIN op 4609 ( update custom_format "German Surround Audio (Sonarr)" )
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('German Surround Audio (Sonarr)', '6.1 channels', 'release_title', 'sonarr', 0, 0);

INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('German Surround Audio (Sonarr)', '6.1 channels', '6.1 Surround');
-- --- END op 4609

-- --- BEGIN op 4610 ( update custom_format "German Surround Audio (Sonarr)" )
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('German Surround Audio (Sonarr)', '7.1 channels', 'release_title', 'sonarr', 0, 0);

INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('German Surround Audio (Sonarr)', '7.1 channels', '7.1 Surround');
-- --- END op 4610

-- --- BEGIN op 4611 ( update quality_profile "[German] Any [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'German Surround Audio', 'radarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'German Surround Audio'
    AND arr_type = 'radarr'
);
-- --- END op 4611

-- --- BEGIN op 4612 ( update quality_profile "[German] Any [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'German Surround Audio (Sonarr)', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'German Surround Audio (Sonarr)'
    AND arr_type = 'sonarr'
);
-- --- END op 4612

-- --- BEGIN op 4613 ( update quality_profile "[German] Any [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'German Surround Audio', 'radarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'German Surround Audio'
    AND arr_type = 'radarr'
);
-- --- END op 4613

-- --- BEGIN op 4614 ( update quality_profile "[German] Any [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'German Surround Audio (Sonarr)', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'German Surround Audio (Sonarr)'
    AND arr_type = 'sonarr'
);
-- --- END op 4614

-- --- BEGIN op 4615 ( update quality_profile "[German] Any + Remux [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'German Surround Audio', 'radarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'German Surround Audio'
    AND arr_type = 'radarr'
);
-- --- END op 4615

-- --- BEGIN op 4616 ( update quality_profile "[German] Any + Remux [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'German Surround Audio (Sonarr)', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'German Surround Audio (Sonarr)'
    AND arr_type = 'sonarr'
);
-- --- END op 4616

-- --- BEGIN op 4617 ( update quality_profile "[German] Any + Remux [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'German Surround Audio', 'radarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'German Surround Audio'
    AND arr_type = 'radarr'
);
-- --- END op 4617

-- --- BEGIN op 4618 ( update quality_profile "[German] Any + Remux [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'German Surround Audio (Sonarr)', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'German Surround Audio (Sonarr)'
    AND arr_type = 'sonarr'
);
-- --- END op 4618

-- --- BEGIN op 4619 ( update quality_profile "[German] FHD [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'German Surround Audio', 'radarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'German Surround Audio'
    AND arr_type = 'radarr'
);
-- --- END op 4619

-- --- BEGIN op 4620 ( update quality_profile "[German] FHD [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'German Surround Audio (Sonarr)', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'German Surround Audio (Sonarr)'
    AND arr_type = 'sonarr'
);
-- --- END op 4620

-- --- BEGIN op 4621 ( update quality_profile "[German] FHD [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'German Surround Audio', 'radarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'German Surround Audio'
    AND arr_type = 'radarr'
);
-- --- END op 4621

-- --- BEGIN op 4622 ( update quality_profile "[German] FHD [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'German Surround Audio (Sonarr)', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'German Surround Audio (Sonarr)'
    AND arr_type = 'sonarr'
);
-- --- END op 4622

-- --- BEGIN op 4623 ( update quality_profile "[German] FHD + Remux [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'German Surround Audio', 'radarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'German Surround Audio'
    AND arr_type = 'radarr'
);
-- --- END op 4623

-- --- BEGIN op 4624 ( update quality_profile "[German] FHD + Remux [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'German Surround Audio (Sonarr)', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'German Surround Audio (Sonarr)'
    AND arr_type = 'sonarr'
);
-- --- END op 4624

-- --- BEGIN op 4625 ( update quality_profile "[German] FHD + Remux [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'German Surround Audio', 'radarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'German Surround Audio'
    AND arr_type = 'radarr'
);
-- --- END op 4625

-- --- BEGIN op 4626 ( update quality_profile "[German] FHD + Remux [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'German Surround Audio (Sonarr)', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'German Surround Audio (Sonarr)'
    AND arr_type = 'sonarr'
);
-- --- END op 4626
