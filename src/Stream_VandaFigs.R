library(tidyverse)
library(ggplot2)
library(scales)
library(EDIutils)

# Package ID: knb-lter-mcm.9022.13 Cataloging System:https://pasta.edirepository.org.
revision <- list_data_package_revisions(
  scope = "knb-lter-mcm",
  identifier = "9022",
  filter = "newest"
)
package_id <- paste(
  "knb-lter-mcm",
  "9022",
  revision,
  sep = "."
)

res = read_data_entity_names(package_id)
raw <- read_data_entity(package_id, entityId = res$entityId[1])
# Parse with .csv reader
vanda <- readr::read_csv(file = raw)

vanda = vanda |> 
  mutate(water_year = if_else(month(date_time) >= 10, year(date_time) + 1, year(date_time)))

vanda |> filter(date_time < as.POSIXct('1970-02-28')) |> 
  ggplot(aes(x = date_time, y = discharge_ls)) + 
  geom_path(linewidth = 0.8, colour = "steelblue4") +
  # geom_point(size = 2, colour = "steelblue4") +
  scale_y_continuous( labels = comma, expand = expansion(mult = c(0, 0.05))) +
  labs(x = "1969-1970", y = expression("Discharge ("*L~s^-1*")"),
    title = "Onyx River discharge at Vanda stream gage",
    caption = "Data source: https://doi.org/10.6073/pasta/396d897ea52433548ca9cb1de7249cc2") +
  theme_bw(base_size = 9) +
  theme(
    panel.background = element_rect(fill = NA, colour = NA),
    plot.background = element_rect(fill = NA, colour = NA),
    panel.grid.minor = element_blank(),
    panel.border = element_blank(),
    axis.line = element_line(colour = "black"),
    plot.title = element_text(face = "bold"),
    plot.caption = element_text(
      hjust = 0, size = 5, colour = "grey40"))
ggsave('figures/stream_VandaQ_1970.png', width = 4, height = 2.5, dpi = 500)
ggsave(
  "figures/stream_VandaQ_1970.png",
  width = 4,
  height = 2.5,
  dpi = 500,
  bg = "transparent",
  device = "png"
)


df_total <- vanda %>%
  arrange(strmgageid, date_time) %>%
  group_by(water_year, strmgageid) %>%
  mutate(
    dt_sec = as.numeric(lead(date_time) - date_time, units = "secs"),
    volume_m3 = discharge_ls * dt_sec / 1000
  ) %>%
  summarise(
    total_discharge_m3 = sum(volume_m3, na.rm = TRUE),
    .groups = "drop"
  )  |> 
  bind_rows(data.frame(water_year = 1978, strmgageid = "onyx_vnda",
                          total_discharge_m3 = 0)) |> 
  bind_rows(data.frame(water_year = 1994, strmgageid = "onyx_vnda",
                       total_discharge_m3 = NA)) |> 
  arrange(water_year)


ggplot(df_total, aes(water_year, total_discharge_m3/1e6)) +
  geom_segment(
    aes(xend = water_year, y = 0, yend = total_discharge_m3/1e6),
    linewidth = 1.5,
    colour = "grey70") +
  geom_point(
    size = 1.5,
    colour = "steelblue4") +
  scale_y_continuous(
    labels = comma,
    expand = expansion(mult = c(0, 0.05))) +
  scale_x_continuous(
    breaks = df_total$water_year[seq(2,58,by = 2)], 
    labels = function(x) paste0(x - 1, "-", substr(x, 3, 4))) +
  labs(
    x = "Water Year",
    y = expression("Total Discharge (10"^6*"m"^3*")"),
    title = "Onyx River at Vanda stream gage in Wright Valley",
    caption = 'Data source: https://doi.org/10.6073/pasta/396d897ea52433548ca9cb1de7249cc2') +
  theme_bw(base_size = 9) +
  theme(
    axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 6),
    panel.background = element_rect(fill = NA, colour = NA),
    plot.background = element_rect(fill = NA, colour = NA),
    panel.grid.minor = element_blank(),
    panel.border = element_blank(),
    axis.line = element_line(colour = "black"),
    plot.title = element_text(face = "bold"),
    plot.caption = element_text(hjust = 0, size = 5, colour = "grey40"))

ggsave('figures/stream_VandaQ.png', width = 4, height = 2.5, dpi = 500, bg = 'transparent')
ggsave(
  "figures/stream_VandaQ.png",
  width = 4,
  height = 2.5,
  dpi = 500,
  bg = "transparent",
  device = "png"
)
