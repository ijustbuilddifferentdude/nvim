---@type LazyPluginSpec
return {
  "sphamba/smear-cursor.nvim",
  event = "VeryLazy", -- загружается после старта, когда всё инициализировалось
  enabled = true,

  opts = {
    stiffness = 0.8, -- Сопротивление движению (0–1)
    trailing_stiffness = 0.6, -- След "растяжения" курсора
    stiffness_insert_mode = 0.7, -- В insert-режиме
    trailing_stiffness_insert_mode = 0.7,
    damping = 0.95, -- Сглаживание/инерция
    damping_insert_mode = 0.95,
    distance_stop_animating = 0.5, -- Когда перестаёт анимироваться

    -- Полезные визуальные параметры
    smear_between_buffers = true, -- След сохраняется между буферами
    smear_between_neighbor_lines = true, -- След между строками
    scroll_buffer_space = true, -- Поддержка при скролле
    smear_insert_mode = true, -- Работает и в insert режиме
  },

  config = function(_, opts)
    local ok, smear = pcall(require, "smear_cursor")
    if not ok then
      vim.notify("smear-cursor.nvim не удалось загрузить", vim.log.levels.ERROR)
      return
    end
    smear.setup(opts)
  end,
}
