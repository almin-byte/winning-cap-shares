wide <- shares %>%
  select(team, tier, roster_pos, rel_share) %>%
  pivot_wider(names_from = roster_pos, values_from = rel_share)

X <- as.matrix(select(wide, -team, -tier))
top <- which(wide$tier == 'Top 5')

gap <- function(idx) {
  sqrt(sum((colMeans(X[idx, ]) - colMeans(X[-idx, ]))^2))
}

observed <- gap(top)
all_splits <- combn(10, 5, gap)
p_value <- mean(all_splits >= observed - 1e-12)

diffs <- tibble(
  position = colnames(X),
  top5 = colMeans(X[top, ]),
  bottom5 = colMeans(X[-top, ])
) %>%
  mutate(difference = top5 - bottom5) %>%
  arrange(desc(difference))

observed
p_value
diffs