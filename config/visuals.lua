-- Timecycle values behind the Graphics tab. A setting whose variable is missing in the game is hidden in the menu.
return {
    -- used while the setting is off
    sunGlare = { lens_artefacts_intensity = 0.0, light_ray_mult = 0.0 },

    -- correct = bright parts of the picture, shift = dark parts
    filter = {
        warm = {
            postfx_correct_col_r = 1.0, postfx_correct_col_g = 0.86, postfx_correct_col_b = 0.62, postfx_correct_cutoff = 0.5,
            postfx_shift_col_r = 1.0, postfx_shift_col_g = 0.72, postfx_shift_col_b = 0.45, postfx_shift_cutoff = 0.3,
        },
        cold = {
            postfx_correct_col_r = 0.72, postfx_correct_col_g = 0.88, postfx_correct_col_b = 1.0, postfx_correct_cutoff = 0.5,
            postfx_shift_col_r = 0.4, postfx_shift_col_g = 0.65, postfx_shift_col_b = 1.0, postfx_shift_cutoff = 0.3,
        },
        movie = {
            postfx_correct_col_r = 1.0, postfx_correct_col_g = 0.84, postfx_correct_col_b = 0.64, postfx_correct_cutoff = 0.7,
            postfx_shift_col_r = 0.2, postfx_shift_col_g = 0.6, postfx_shift_col_b = 0.75, postfx_shift_cutoff = 0.4,
        },
    },
}
