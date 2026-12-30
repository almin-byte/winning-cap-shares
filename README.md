# Winning Cap Shares

Do the NFL's bottom-five teams divide their salary cap across positions differently from the top-five teams? (2025 season)

**Short answer:** I found no evidence of a difference (exact permutation test, p = .841). With only five teams per group, this does not show that the two groups spend the same way.

![Relative cap allocation by position](fig-05.png)

## Teams

Teams were ranked by 2026 draft order (without trades).

- **Top five:** Seahawks, Patriots, Rams, Broncos, Texans
- **Bottom five:** Raiders, Jets, Cardinals, Titans, Giants

## Method

1. Kept players listed as active or reserve on Week 18 rosters.
2. Summed each player's cap percentage by team and position. Kickers, punters and long snappers are combined as special teams (ST).
3. Divided each position's share by the team's total for listed players, so dead cap is excluded and each team adds to 100%.
4. Compared the two groups' average allocations with an exact permutation test over all 252 ways of splitting 10 teams into two groups of five. The test statistic is the Euclidean distance between the group averages.

I used one observation per team because the question is about how teams budget, and players on the same team share one cap.

## Results

The observed distance was 0.068 (p = .841). The largest descriptive differences are below. Positions were not tested individually.

| Position | Top five | Bottom five |
|---|---|---|
| Offensive line | 19.1% | 23.3% |
| Quarterback | 11.3% | 7.6% |
| Tight end | 6.9% | 4.1% |
| Defensive line | 17.1% | 19.1% |

## Limitations

- Five teams per group means only fairly large differences could be detected.
- This covers one season, so it says nothing about other years.
- Players who were not active or reserve in Week 18 are left out.
- Dead cap varied widely between teams and is not part of the position comparison.
- The analysis is observational and cannot show that spending choices cause winning or losing.

## Data

- Rosters and contracts: [nflreadr](https://nflreadr.nflverse.com/) (contract data originally from Over The Cap), pulled 12/29/2026.
- Dead cap: entered by hand from Spotrac, accessed 12/27/2026.

The data is downloaded when the code runs, so later updates may change the results.

## Running the code

Install the packages:

```r
install.packages(c("tidyverse", "nflreadr", "ggthemes"))
```

Open `winning_cap_shares_project.Rproj`, then run these in order in the same R session:

1. `01-load-data.R`
2. `02-exploratory-analysis.R`
3. `03-permutation-test.R`

## AI assistance

I used Claude for help with code and drafting this README.