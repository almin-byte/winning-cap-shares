library(tidyverse)
library(ggrepel)
library(nflreadr)
library(nflplotR)
library(ggthemes)

contracts <- load_contracts()
rosters <- load_rosters(2025)

top_5 <- c("SEA", "NE", "LA", "DEN", "HOU")
bottom_5 <- c("LV", "NYJ", "ARI", "TEN", "NYG")

# End-of-season rosters (Week 18 ACT & RES only)
filtered_rosters <- load_rosters_weekly(2025) %>%
  mutate(team = clean_team_abbrs(team)) %>%
  filter(
    week == 18,
    team %in% c(top_5, bottom_5),
    status %in% c("ACT", "RES")
  ) %>%
  mutate(tier = if_else(team %in% top_5, "Top 5", "Bottom 5")) %>%
  distinct(gsis_id, .keep_all = TRUE) %>%
  select(gsis_id, roster_team = team, tier, roster_pos = position)

# Unnest season_history & deduplicate multiple contracts per player
cap_2025 <- load_contracts() %>%
  filter(!is.na(gsis_id)) %>%
  select(gsis_id, player, is_active, year_signed, season_history) %>%
  unnest(season_history) %>%
  filter(year == "2025") %>%
  mutate(cap_team = clean_team_abbrs(team)) %>%
  # Keep the most recent/active contract if a player had an extension or 2 deals in 2025
  arrange(desc(is_active), desc(year_signed)) %>%
  distinct(gsis_id, cap_team, .keep_all = TRUE)

# inner join on gsis_id and team
final_cap_data <- cap_2025 %>%
  inner_join(
    filtered_rosters,
    by = c("gsis_id" = "gsis_id", "cap_team" = "roster_team")
  )