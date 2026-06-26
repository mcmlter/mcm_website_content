library(tidyverse)
library(ggplot2)
library(scales)

# Package ID: knb-lter-mcm.7003.25 Cataloging System:https://pasta.edirepository.org.
# Data set title: High-frequency, hourly, and daily measurements from Lake Bonney Meteorological Station (BOYM), McMurdo Dry Valleys, Antarctica (1993-2025, ongoing).
inUrl1  ="https://pasta.lternet.edu/package/data/eml/knb-lter-mcm/7003/25/56fd122d4e61c0bfa414b3050bd6a7d5"
infile1 <- tempfile()
download.file(inUrl1,infile1,method="curl")
bonney <- read_csv(infile1)

# Data set title: High-frequency, hourly, and daily measurements from Lake Hoare Meteorological Station (HOEM), McMurdo Dry Valleys, Antarctica (1993-2025, ongoing).
inURL2 = "https://pasta.lternet.edu/package/data/eml/knb-lter-mcm/7011/22/90d844ff46de094c905bbdc4e7db1ac8"
infile2 <- tempfile()
download.file(inURL2,infile2,method="curl")
hoare <- read_csv(infile2)

bonney = bonney |> 
  mutate(water_year = if_else(month(date_time) >= 10, year(date_time) + 1, year(date_time)))


bonney |> filter(date_time > as.POSIXct('2025-10-01')) |> 
  ggplot(aes(x = date_time, y = airtemp_3m_degc)) + 
  geom_path(linewidth = 0.5, colour = "steelblue4") +
  # geom_point(size = 2, colour = "steelblue4") +
  scale_y_continuous( labels = comma, expand = expansion(mult = c(0, 0.05))) +
  labs(x = "2025-26", y = "Air Temperature (°C)",
    title = "Lake Bonney meteorological station",
    caption = "Data source: https://doi.org/10.6073/pasta/67ffb904547fcd83b425b23833f60c94") +
  theme_minimal(base_size = 9) +
  theme(
    panel.grid.minor = element_blank(),
    panel.border = element_blank(),
    axis.line = element_line(colour = "black"),
    plot.title = element_text(face = "bold"),
    plot.caption = element_text(hjust = 0, size = 5, colour = "grey40"))

ggsave('figures/met_BOYM_2025.png', width = 4, height = 2.5, dpi = 500)

hoare |> filter(date_time > as.POSIXct('2011-10-01') &
                  date_time < as.POSIXct('2013-10-01')) |> 
  ggplot(aes(x = date_time, y = airtemp_3m_degc)) + 
  geom_path(linewidth = 0.8, colour = "steelblue4") 

df_total <- hoare %>%
  filter(!is.na(airtemp_3m_degc)) |> 
  arrange(date_time) %>%
  group_by(year = year(date_time)) %>%
  filter(n() > 4*24*330) |> 
  summarise(
    airtemp_3m_degc = mean(airtemp_3m_degc, na.rm = TRUE),
    .groups = "drop") 

ggplot(df_total, aes(year, airtemp_3m_degc)) +
  geom_point(size = 1.5, fill = "red1", shape = 21, stroke = 0.3) +
  labs(
    x = "Water Year",
    y = "Annual air temperature (°C)",
    title = "Lake Hoare meteorological station",
    caption = 'Data source: https://doi.org/10.6073/pasta/b6e91f4f08d6027d4649a3009eaef536') +
  theme_minimal(base_size = 9) +
  theme(
    axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 6),
    panel.grid.minor = element_blank(),
    panel.border = element_blank(),
    axis.line = element_line(colour = "black"),
    plot.title = element_text(face = "bold"),
    plot.caption = element_text(hjust = 0, size = 5, colour = "grey40"))

ggsave('figures/met_HOEM_annual.png', width = 4, height = 2.5, dpi = 500)
