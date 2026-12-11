-- @operation: export
-- @entity: batch
-- @name: pcd: require German in German matrix profiles
-- @exportedAt: 2026-12-11T00:00:00.000Z

-- --- BEGIN ( create custom_format "German missing" )
insert into "custom_formats" ("name", "description") values ('German missing', '');
update "custom_formats" set "description" = 'zuricos: neither the parsed languages nor the release title contain German. German matrix profiles -35000 in Radarr and Sonarr: the 10000 minimum is a score sum, and audio, remux, resolution and group scores alone can exceed it, so without this format an English-only release could qualify. Same conditions as the TRaSH format Not German or English, without its English exception.' where "name" = 'German missing' and "description" = '';
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('German missing', 'Not German Language', 'language', 'all', 1, 1);
INSERT INTO condition_languages (custom_format_name, condition_name, language_name, except_language) VALUES ('German missing', 'Not German Language', 'German', 0);
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('German missing', 'Not German in Title', 'release_title', 'all', 1, 1);
INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('German missing', 'Not German in Title', 'Not German in Title');
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'German missing', 'radarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'German missing', 'sonarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'German missing', 'radarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'German missing', 'sonarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any + Remux [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'German missing', 'radarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'German missing', 'sonarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any + Remux [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'German missing', 'radarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'German missing', 'sonarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'German missing', 'radarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'German missing', 'sonarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'German missing', 'radarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'German missing', 'sonarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD + Remux [no-up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'German missing', 'radarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'German missing', 'sonarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD + Remux [up]" )
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'German missing', 'radarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'radarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'German missing', 'sonarr', -35000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'German missing'
    AND arr_type = 'sonarr'
);
-- --- END
