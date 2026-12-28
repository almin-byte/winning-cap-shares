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

ggsave('fig-02.png')

special_teams = c('K', 'P', 'LS')

cap_tier_pos = final_cap_data %>%
  select(tier, team, roster_pos, cap_number) %>%
  mutate(
    is_st = roster_pos %in% special_teams,
    roster_pos = if_else(is_st, 'ST', roster_pos),
    row_id = if_else(is_st, 0L, row_number())
  ) %>%
  group_by(tier, team, roster_pos, row_id) %>%
  summarize(
    cap_number = sum(cap_number),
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

ggsave('fig-03.png')