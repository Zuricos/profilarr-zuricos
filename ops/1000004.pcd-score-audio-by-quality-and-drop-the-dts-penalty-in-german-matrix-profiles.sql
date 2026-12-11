-- @operation: export
-- @entity: batch
-- @name: pcd: score audio by quality and drop the DTS penalty in German matrix profiles
-- @exportedAt: 2026-12-11T00:00:00.000Z

-- --- BEGIN ( update custom_format "DTS (any)" )
update "custom_formats" set "description" = 'zuricos: any DTS variant in the release title (DTS, DTS-HD MA/HRA, DTS-ES, DTS:X), also when the title names TrueHD/Atmos too. Unscored (0) in the German matrix profiles: players that bitstream DTS need no penalty, and the DTS codec formats carry the TRaSH scores again. Kept for an easy rollback to a DTS penalty.' where "name" = 'DTS (any)' and "description" = 'zuricos: any DTS variant in the release title (DTS, DTS-HD MA/HRA, DTS-ES, DTS:X), also when the title names TrueHD/Atmos too. The LG projector has no DTS licence, so Jellyfin transcodes the audio and copies the whole video into its transcode folder. German matrix profiles -7000 in Radarr and Sonarr: a DTS remux ranks below a DD+ WEB; the five Radarr DTS codec scores are 0.';
-- --- END

-- --- BEGIN ( update custom_format "Audio codec unknown" )
update "custom_formats" set "description" = 'zuricos: the release title names no audio codec (TrueHD, Atmos, DTS family, DD+, DD, AAC, FLAC, PCM, MP3/MP2/Opus/Vorbis). Unscored (0) in the German matrix profiles: it guarded the former DTS penalty at grab time; with no negative codec scores an imported file never scores below its release title.' where "name" = 'Audio codec unknown' and "description" = 'zuricos: the release title names no audio codec (TrueHD, Atmos, DTS family, DD+, DD, AAC, FLAC, PCM, MP3/MP2/Opus/Vorbis). German matrix profiles -3000 in Radarr and Sonarr. Grab-time guard for the DTS (any) penalty: German remux titles often omit the codec, so a hidden-DTS release looked like an upgrade of an existing DTS file and was downloaded, then rejected at import. Imported files are named with their real codec, so this format does not apply to them.';
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any [no-up]" )
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'radarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'radarr' and "score" = -3000;
update "quality_profile_custom_formats" set "score" = 4500 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2500 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2000 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1500 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1250 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'sonarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [no-up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'sonarr' and "score" = -3000;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'TrueHD', 'sonarr', 2750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'TrueHD'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'DTS X', 'sonarr', 4500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'DTS X'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'DTS-HD MA', 'sonarr', 2500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'DTS-HD MA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'FLAC', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'FLAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'PCM', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'PCM'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'DTS-HD HRA', 'sonarr', 2000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'DTS-HD HRA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'DD+', 'sonarr', 1750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'DD+'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'DTS-ES', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'DTS-ES'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'DTS', 'sonarr', 1250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'DTS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'AAC', 'sonarr', 1000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'AAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [no-up]', 'DD', 'sonarr', 750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [no-up]'
    AND custom_format_name = 'DD'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any [up]" )
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'radarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'radarr' and "score" = -3000;
update "quality_profile_custom_formats" set "score" = 4500 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2500 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2000 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1500 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1250 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'sonarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any [up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'sonarr' and "score" = -3000;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'TrueHD', 'sonarr', 2750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'TrueHD'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'DTS X', 'sonarr', 4500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'DTS X'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'DTS-HD MA', 'sonarr', 2500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'DTS-HD MA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'FLAC', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'FLAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'PCM', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'PCM'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'DTS-HD HRA', 'sonarr', 2000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'DTS-HD HRA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'DD+', 'sonarr', 1750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'DD+'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'DTS-ES', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'DTS-ES'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'DTS', 'sonarr', 1250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'DTS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'AAC', 'sonarr', 1000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'AAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any [up]', 'DD', 'sonarr', 750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any [up]'
    AND custom_format_name = 'DD'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any + Remux [no-up]" )
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'radarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'radarr' and "score" = -3000;
update "quality_profile_custom_formats" set "score" = 4500 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2500 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2000 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1500 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1250 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'sonarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [no-up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'sonarr' and "score" = -3000;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'TrueHD', 'sonarr', 2750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'TrueHD'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'DTS X', 'sonarr', 4500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'DTS X'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'DTS-HD MA', 'sonarr', 2500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'DTS-HD MA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'FLAC', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'FLAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'PCM', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'PCM'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'DTS-HD HRA', 'sonarr', 2000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'DTS-HD HRA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'DD+', 'sonarr', 1750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'DD+'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'DTS-ES', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'DTS-ES'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'DTS', 'sonarr', 1250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'DTS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'AAC', 'sonarr', 1000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'AAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [no-up]', 'DD', 'sonarr', 750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [no-up]'
    AND custom_format_name = 'DD'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] Any + Remux [up]" )
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'radarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'radarr' and "score" = -3000;
update "quality_profile_custom_formats" set "score" = 4500 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2500 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2000 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1500 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1250 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'sonarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] Any + Remux [up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'sonarr' and "score" = -3000;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'TrueHD', 'sonarr', 2750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'TrueHD'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'DTS X', 'sonarr', 4500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'DTS X'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'DTS-HD MA', 'sonarr', 2500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'DTS-HD MA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'FLAC', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'FLAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'PCM', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'PCM'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'DTS-HD HRA', 'sonarr', 2000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'DTS-HD HRA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'DD+', 'sonarr', 1750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'DD+'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'DTS-ES', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'DTS-ES'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'DTS', 'sonarr', 1250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'DTS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'AAC', 'sonarr', 1000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'AAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] Any + Remux [up]', 'DD', 'sonarr', 750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] Any + Remux [up]'
    AND custom_format_name = 'DD'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD [no-up]" )
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'radarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'radarr' and "score" = -3000;
update "quality_profile_custom_formats" set "score" = 4500 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2500 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2000 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1500 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1250 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'sonarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [no-up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'sonarr' and "score" = -3000;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'TrueHD', 'sonarr', 2750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'TrueHD'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'DTS X', 'sonarr', 4500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'DTS X'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'DTS-HD MA', 'sonarr', 2500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'DTS-HD MA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'FLAC', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'FLAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'PCM', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'PCM'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'DTS-HD HRA', 'sonarr', 2000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'DTS-HD HRA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'DD+', 'sonarr', 1750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'DD+'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'DTS-ES', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'DTS-ES'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'DTS', 'sonarr', 1250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'DTS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'AAC', 'sonarr', 1000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'AAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [no-up]', 'DD', 'sonarr', 750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [no-up]'
    AND custom_format_name = 'DD'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD [up]" )
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'radarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'radarr' and "score" = -3000;
update "quality_profile_custom_formats" set "score" = 4500 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2500 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2000 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1500 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1250 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'sonarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD [up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'sonarr' and "score" = -3000;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'TrueHD', 'sonarr', 2750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'TrueHD'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'DTS X', 'sonarr', 4500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'DTS X'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'DTS-HD MA', 'sonarr', 2500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'DTS-HD MA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'FLAC', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'FLAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'PCM', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'PCM'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'DTS-HD HRA', 'sonarr', 2000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'DTS-HD HRA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'DD+', 'sonarr', 1750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'DD+'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'DTS-ES', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'DTS-ES'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'DTS', 'sonarr', 1250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'DTS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'AAC', 'sonarr', 1000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'AAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD [up]', 'DD', 'sonarr', 750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD [up]'
    AND custom_format_name = 'DD'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD + Remux [no-up]" )
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'radarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'radarr' and "score" = -3000;
update "quality_profile_custom_formats" set "score" = 4500 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2500 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2000 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1500 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1250 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'sonarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [no-up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'sonarr' and "score" = -3000;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'TrueHD', 'sonarr', 2750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'TrueHD'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'DTS X', 'sonarr', 4500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'DTS X'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'DTS-HD MA', 'sonarr', 2500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'DTS-HD MA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'FLAC', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'FLAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'PCM', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'PCM'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'DTS-HD HRA', 'sonarr', 2000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'DTS-HD HRA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'DD+', 'sonarr', 1750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'DD+'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'DTS-ES', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'DTS-ES'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'DTS', 'sonarr', 1250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'DTS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'AAC', 'sonarr', 1000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'AAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [no-up]', 'DD', 'sonarr', 750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [no-up]'
    AND custom_format_name = 'DD'
    AND arr_type = 'sonarr'
);
-- --- END

-- --- BEGIN ( update quality_profile "[German] FHD + Remux [up]" )
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'radarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'radarr' and "score" = -3000;
update "quality_profile_custom_formats" set "score" = 4500 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS X' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2500 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS-HD MA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 2000 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS-HD HRA' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1500 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS-ES' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 1250 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS' and "arr_type" = 'radarr' and "score" = 0;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'DTS (any)' and "arr_type" = 'sonarr' and "score" = -7000;
update "quality_profile_custom_formats" set "score" = 0 where "quality_profile_name" = '[German] FHD + Remux [up]' and "custom_format_name" = 'Audio codec unknown' and "arr_type" = 'sonarr' and "score" = -3000;
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'TrueHD', 'sonarr', 2750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'TrueHD'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'DTS X', 'sonarr', 4500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'DTS X'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'DTS-HD MA', 'sonarr', 2500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'DTS-HD MA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'FLAC', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'FLAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'PCM', 'sonarr', 2250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'PCM'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'DTS-HD HRA', 'sonarr', 2000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'DTS-HD HRA'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'DD+', 'sonarr', 1750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'DD+'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'DTS-ES', 'sonarr', 1500
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'DTS-ES'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'DTS', 'sonarr', 1250
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'DTS'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'AAC', 'sonarr', 1000
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'AAC'
    AND arr_type = 'sonarr'
);
INSERT INTO quality_profile_custom_formats (quality_profile_name, custom_format_name, arr_type, score)
SELECT '[German] FHD + Remux [up]', 'DD', 'sonarr', 750
WHERE NOT EXISTS (
  SELECT 1 FROM quality_profile_custom_formats
  WHERE quality_profile_name = '[German] FHD + Remux [up]'
    AND custom_format_name = 'DD'
    AND arr_type = 'sonarr'
);
-- --- END
