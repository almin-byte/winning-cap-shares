pos_cap_summary <- final_cap_data %>%
  group_by(tier, cap_team, roster_pos) %>%
  summarise(
    total_cap_hit = sum(cap_number, na.rm = TRUE),
    total_cap_prp = sum(cap_percent, na.rm = TRUE),
    player_count = n(),
    .groups = "drop"
  )

pos_cap_summary <- pos_cap_summary %>%
  mutate(
    total_cap_pct = total_cap_prp * 100,
    .before = player_count
  )

pos_cap <- pos_cap_summary %>%
  group_by(roster_pos, tier) %>%
  summarize(
    mean_cap_hit = mean(total_cap_hit),
    mean_cap_pct = mean(total_cap_pct),
    total_player_count = sum(player_count)
  )

pos_cap %>%
  ggplot(aes(x = fct_reorder(roster_pos, mean_cap_hit, .fun=sum, .desc=TRUE), 
             y = mean_cap_hit, fill = fct_relevel(tier, 'Top 5'))) +
  geom_col(position = 'dodge') +
  labs(
    title = 'Salary Cap Hits by Position in 2025',
    subtitle = 'How do cap hits vary by position for top-five teams versus bottom-five teams?',
    x = 'Position',
    y = 'Mean Cap Hit (millions)',
    fill = ''
  ) +
  theme_fivethirtyeight() +
  theme(axis.title = element_text()) +
  scale_fill_manual(
    values = c(
      'Bottom 5' = 'salmon',
      'Top 5' = 'steelblue'
    )
  )

ggsave('fig-02.png', width = 10, height = 5.5, units = 'in', dpi = 300)

special_teams = c('K', 'P', 'LS')

cap_tier_pos = final_cap_data %>%
  select(tier, team, roster_pos, cap_number, cap_percent) %>%
  mutate(
    is_st = roster_pos %in% special_teams,
    roster_pos = if_else(is_st, 'ST', roster_pos),
    row_id = if_else(is_st, 0L, row_number())
  ) %>%
  group_by(tier, team, roster_pos, row_id) %>%
  summarize(
    cap_number = sum(cap_number),
    cap_percent = sum(cap_percent),
    .groups = 'drop'
  ) %>%
  select(-row_id)


cap_tier_pos %>%
  ggplot(aes(sample = cap_number)) +
  stat_qq(alpha = 0.6) +
  stat_qq_line(color = 'red') + 
  facet_wrap(~ roster_pos, scales = 'free', ncol = 4) +
  labs(
    title = 'Q-Q Plots by Position',
    x = 'Theoretical Quantiles',
    y = 'Sample Quantiles'
  )

ggsave('fig-03.png', width = 10, height = 5.5, units = 'in', dpi = 300)

shares <- cap_tier_pos %>%
  group_by(tier, team, roster_pos) %>%
  summarize(
    cap_share = sum(cap_percent)
  )

shares_plot_df <- shares %>%
  mutate(
    tier = factor(tier, levels = c("Top 5", "Bottom 5")),
    roster_pos = factor(roster_pos,
                        levels = c("QB", "RB", "WR", "TE", "OL", "DL", "LB", "DB", "ST")),
    unit = case_when(
      roster_pos %in% c("QB", "RB", "WR", "TE", "OL") ~ "Offense",
      roster_pos %in% c("DL", "LB", "DB") ~ "Defense",
      TRUE ~ "Special Teams"
    ),
    unit = factor(unit, levels = c("Offense", "Defense", "Special Teams"))
  )

dodge <- position_dodge(width = 0.6)

ggplot(shares_plot_df, aes(roster_pos, cap_share, color = tier)) +
  geom_point(position = position_jitterdodge(jitter.width = 0.1,
                                             jitter.height = 0, dodge.width = 0.6, seed = 1),
             size = 2, alpha = 0.6) +
  stat_summary(fun = mean, geom = "crossbar", width = 0.5,
               linewidth = 0.4, position = dodge) +
  facet_grid(~ unit, scales = "free_x", space = "free_x") +
  scale_y_continuous(labels = scales::label_percent(accuracy = 1)) +
  scale_color_manual(values = c("Top 5" = "#0072B2", "Bottom 5" = "#D55E00")) +
  labs(
    title = "Cap allocation by position, 2025",
    subtitle = "Each dot is one team, horizontal lines show tier averages",
    x = NULL, y = "Share of salary cap", color = NULL
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "top",
        panel.grid.major.x = element_blank(),
        strip.text = element_text(face = "bold"))

ggsave('fig-04.png', width = 10, height = 5.5, units = 'in', dpi = 300)

dead_cap_share <- tibble(
  team = c('Cardinals', 'Giants', 'Jets', 'Raiders', 'Titans',
           'Broncos', 'Patriots', 'Rams', 'Seahawks', 'Texans'),
  dead_cap_pct = c(.102, .122, .387, .247, .211,
                   .163, .162, .207, .311, .232)
)

totals <-
  shares %>%
  group_by(tier, team) %>%
  summarize(
    total_cap_pct = sum(cap_share),
    .groups = 'drop'
  ) %>%
  inner_join(
    dead_cap_share,
    by = 'team'
  )

ggplot(totals, aes(x = team, fill = total_cap_pct)) +
  geom_bar()

totals %>%
  pivot_longer(c(total_cap_pct, dead_cap_pct),
               names_to = "type", values_to = "pct") %>%
  mutate(
    tier = factor(tier, levels = c("Top 5", "Bottom 5")),
    type = factor(type, levels = c("dead_cap_pct", "total_cap_pct"),
                  labels = c("Dead cap", "Listed players"))
  ) %>%
  ggplot(aes(pct, reorder(team, pct, sum), fill = type)) +
  geom_col() +
  facet_grid(tier ~ ., scales = "free_y", space = "free_y") +
  scale_x_continuous(labels = scales::label_percent(accuracy = 1)) +
  scale_fill_manual(values = c("Dead cap" = "grey60",
                               "Listed players" = "#0072B2")) +
  labs(title = "Salary cap use by team, 2025",
       x = "Share of salary cap", y = NULL, fill = NULL,
       caption = "Bars may not reach 100% because of unused cap space, excluded charges, or team cap adjustments.") +
  theme_minimal(base_size = 13) +
  theme(legend.position = "top")

ggsave('fig-05.png', width = 10, height = 5.5, units = 'in', dpi = 300)

shares <- shares %>%
  group_by(team) %>%
  mutate(rel_share = cap_share / sum(cap_share)) %>%
  ungroup()

shares_plot_df <- shares %>%
  mutate(
    tier = factor(tier, levels = c("Top 5", "Bottom 5")),
    roster_pos = factor(roster_pos,
                        levels = c("QB", "RB", "WR", "TE", "OL", "DL", "LB", "DB", "ST")),
    unit = case_when(
      roster_pos %in% c("QB", "RB", "WR", "TE", "OL") ~ "Offense",
      roster_pos %in% c("DL", "LB", "DB") ~ "Defense",
      TRUE ~ "Special Teams"
    ),
    unit = factor(unit, levels = c("Offense", "Defense", "Special Teams"))
  )

dodge <- position_dodge(width = 0.6)

ggplot(shares_plot_df, aes(roster_pos, rel_share, color = tier)) +
  geom_point(position = position_jitterdodge(jitter.width = 0.1,
                                             jitter.height = 0, dodge.width = 0.6, seed = 1),
             size = 2, alpha = 0.6) +
  stat_summary(fun = mean, geom = "crossbar", width = 0.5,
               linewidth = 0.4, position = dodge) +
  facet_grid(~ unit, scales = "free_x", space = "free_x") +
  scale_y_continuous(labels = scales::label_percent(accuracy = 1)) +
  scale_color_manual(values = c("Top 5" = "#0072B2", "Bottom 5" = "#D55E00")) +
  labs(
    title = "Relative cap allocation by position, 2025",
    subtitle = "Each dot is one team, horizontal lines show tier averages",
    x = NULL, y = "Relative share of salary cap", color = NULL,
    caption = 'Relative share = Cap share / Percentage of cap used'
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "top",
        panel.grid.major.x = element_blank(),
        strip.text = element_text(face = "bold"))

ggsave('fig-06.png', width = 10, height = 5.5, units = 'in', dpi = 300)