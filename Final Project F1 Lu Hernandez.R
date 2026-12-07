## Linear regration in F1 By Lu HErnández 
##Hi John, it´s me, again! :D

## Data: f1dataR package (2025 season)
## Question: How does tire usage during the Sprint race affect
## the performance of F1 cars in the main race?

##Libraries to use in this project

library(tidyverse)
library(f1dataR)
reticulate::use_virtualenv("f1dataR_env")

## Save FastF1 downloads so I don't download them again

options(f1dataR.cache = "C:/Users/Luisa Hernandez/Documents/2026/PRATT/Estadistica/f1_cache")

## Load the calendar


calendar <- load_schedule(season = 2025)

##Crate a new column for Sprint races in binaries

calendar <- calendar %>%
  mutate(
    sprint = if_else(is.na(sprint_date), "No", "Yes"))

## Clean and remove al the info i don´t need
calendar <- calendar %>%
  select(
    round,race_name,sprint)

##The round numbers were in text, so i changed as a number

calendar <- calendar %>%
  mutate(round = as.numeric(round))

glimpse(calendar)

## Exploration test with Australia and China info
## I tested this races to understand the data. I remove them at the end.

load_circuits(season = "2025")

australia <- load_results(season = 2025, round = 1)
glimpse(australia)

china <- load_results(season = 2025, round = 2)
glimpse(china)

## I have to asign the round number to every table, Ex: China = Round 2, bc its the 
## second race in the calendar, and i have to match them later.(test)

australia <- australia %>%
  mutate(round = 1)

china <- china %>%
  mutate(round = 2)


rm(china)
rm(australia)

## Now, i´ll put all the 24 races in a table (Whit this, i dont need to asign 
##the column round to every race) 

results <- map(1:24, \(r) load_results(season = 2025, round = r) %>%
                 mutate(round = r)) %>%
  list_rbind()

glimpse(results) ##Checking the data structure

##Clean, select the columns i need and turn to numbers the columns that appears
## in text (grid, position and points)

results <- results %>%
  select(
    round,driver_id,constructor_id,grid,position,points,status)

results <- results %>%
  mutate(
    grid = as.numeric(grid),
    position = as.numeric(position),
    points = as.numeric(points)
  )

glimpse(results)

## Join the tables; Calendar and results

results <- results %>%
  left_join(calendar, by = "round")

glimpse(results)
summary(results)

count(results, status)

## Status has 5 categories. I keep only drivers who finished
## (Finished or Lapped), because a retirement, a disqualification
## or not starting does not show the effect of tire strategy.

finished <- results %>%
  filter(status %in% c("Finished", "Lapped"))

## I'll work just with the top 3 teams in the constructors' championship
## and create 

load_standings(season = 2025, type = "constructor")

top3 <- finished %>%
  filter(constructor_id %in% c("mclaren","mercedes","red_bull") 
  ) %>%
  mutate(positions_gained = grid - position)

glimpse(top3)
count(top3, constructor_id)
count(top3, sprint)      

##The mean and sd 

top3 %>%
  group_by(sprint) %>%
  summarise(
    n = n(),
    mean_gained = mean(positions_gained),
    sd_gained = sd(positions_gained)
  )

gained_summary <- top3 %>%
  group_by(sprint) %>%
  summarise(
    n = n(),
    mean = mean(positions_gained),
    sd = sd(positions_gained)
  ) %>%
  mutate(measure = "Mean positions gained")



## The fist intento of a Linear regretion

model1 <- lm(positions_gained ~ sprint, data = top3)
summary(model1)

model2 <- lm(positions_gained ~ sprint + grid + constructor_id, data = top3)
summary(model2)

summary(model2)$r.squared
summary(model2)$adj.r.squared

confint(model2)

## ggplot

ggplot(top3, aes(x = sprint, y = positions_gained)) +
  geom_boxplot() +
  labs(
    title = "Positions gained in the main race, with and without the Sprint",
    x = "Sprint Weekend",
    y = "Positions gained (grid − finish)"
  ) 

## Scatter plot
## John, here i had a lot of problem of visualization with the dots
##The looked like a grid, overlaped
## with this geom_jitter(width = 0.2, height = 0.2, alpha = 0.6) +
##I jus moved out to the everlaped :D

scatter_grid <- ggplot(top3, aes(x = grid, y = positions_gained, color = sprint)) +
  geom_jitter(width = 0.2, height = 0.2, alpha = 0.6) +
  geom_smooth(method = "lm", se = TRUE) +
  scale_color_manual(values = c("No" = "#6B6B75", "Yes" = "#D7261E")) +
  labs(
    title = "Starting further back means more positions gained, with or without a Sprint",
    x = "Starting grid position",
    y = "Positions gained (grid − finish)",
    color = "Sprint weekend"
  ) +
  theme_minimal()

scatter_grid

ggsave("scatter_grid.pdf", scatter_grid, width = 7.5, height = 5)

## About the tires 
## tire data for China

laps_china <- load_session_laps(season = 2025,
                                round = 2, session = "R")

glimpse(laps_china)

## Number of stops in china (test)

laps_china %>%
  group_by(driver) %>%
  summarise(n_stops = max(stint) - 1)

## used tires in china

stints_china <- laps_china %>%
  group_by(driver, stint) %>%
  summarise(
    compound = first(compound),
    fresh = first(fresh_tyre)
  )

## Used tired by pilot

stints_china %>%
  group_by(driver) %>%
  summarise(
    n_stops = n() - 1,
    used_sets = sum(fresh == FALSE)
  )
rm(laps_china)
rm(stints_china)

## About the tires , mapping all the races)

laps <- map(1:24, \(r) load_session_laps(season = 2025, round = r, session = "R") %>%
              mutate(round = r) %>%
              select(round, driver, team, lap_number, stint, compound, tyre_life, fresh_tyre)) %>%
  list_rbind()

laps %>%
  group_by(round, driver, stint) %>%
  summarise(laps = n()) %>%
  filter(laps == 1) %>%
  ungroup() %>%
  count(round)

pitstops <- map(1:24, \(r) load_pitstops(season = 2025, round = r) %>%
                  mutate(round = r)) %>%
  list_rbind()

pitstops %>%
  filter(round == 1, driver_id == "max_verstappen")


## Count pit stops per driver and race (without Australia and Canada)
stops <- pitstops %>%
  filter(!round %in% c(1, 10)) %>%
  count(round, driver_id, name = "n_stops")

glimpse(stops)

## Join Stops & Pilot

top3 <- top3 %>%
  left_join(stops, by = c("round", "driver_id"))

count(top3, is.na(n_stops))

stops_summary <- top3 %>%
  group_by(sprint) %>%
  summarise(
    n = sum(!is.na(n_stops)),
    mean = mean(n_stops, na.rm = TRUE),
    sd = sd(n_stops, na.rm = TRUE)
  ) %>%
  mutate(measure = "Mean pit stops")  

fig2_data <- bind_rows(gained_summary, stops_summary)

fig2_data

## Descriptive table: pit stops with and without Sprint

top3 %>%
  group_by(sprint) %>%
  summarise(
    n = sum(!is.na(n_stops)),
    mean_stops = mean(n_stops, na.rm = TRUE),
    sd_stops = sd(n_stops, na.rm = TRUE)
    
  )

## Model 3 

model3 <- lm(n_stops ~ sprint + constructor_id, data = top3)
summary(model3)

## Robustness check: all 10 teams

all_teams <- finished %>%
  mutate(positions_gained = grid - position) %>%
  left_join(stops, by = c("round", "driver_id"))

count(all_teams, sprint)

## Model 4 and 5 

model4 <- lm(positions_gained ~ sprint + grid + constructor_id, data = all_teams)
summary(model4)

model5 <- lm(n_stops ~ sprint + constructor_id, data = all_teams)
summary(model5)

