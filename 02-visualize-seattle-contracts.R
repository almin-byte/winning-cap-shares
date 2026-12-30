sea_contracts <- contracts %>%
  filter(team == 'Seahawks' & is_active == TRUE) %>%
  arrange(desc(apy)) %>%
  drop_na(player, apy)

sea_contracts[sea_contracts$player == 'Rashid Shaheed', 'draft_overall'] <- 262

top_10_sea <- sea_contracts %>%
  slice_max(order_by = apy, n = 10)

sea_p <- sea_contracts %>%
  drop_na(draft_overall) %>%
  ggplot(aes(x = draft_overall, y = apy)) +
  geom_point(color = 'grey60') +
  geom_text_repel(
    data = top_10_sea,
    aes(label = player),
    min.segment.length = 0,
    box.padding = .5
  ) +
  geom_point(data = top_10_sea, color = 'red', size=2.5)

sea_p_refined <- sea_p +
  labs(
    title = 'Contract APY vs. Overall Draft Position of the Seahawks',
    subtitle = 'How does contract APY change by draft overall?',
    x = 'Overall Draft Position',
    y = 'Contract APY (millions)',
    caption = 'Rashid Shaheed was undrafted'
  ) +
  theme_fivethirtyeight() +
  theme(axis.title = element_text())

sea_p_refined
ggsave('fig-01.png', width = 10, height = 5.5, units = 'in', dpi = 300)