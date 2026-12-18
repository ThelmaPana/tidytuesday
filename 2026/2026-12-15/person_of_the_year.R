library(tidyverse)

# Time magazine Person of the Year, 1927-2026: age pyramid of the designees

tuesdata <- tidytuesdayR::tt_load(2026, week = 50)

# Gras : le style "bold" d'Inter pointe vers la police variable, rendue en
# poids normal. On enregistre le fichier statique Inter-Bold.ttf sous un nom
# à part (pour la session seulement).
inter_bold <- systemfonts::system_fonts() |>
    filter(basename(path) == "Inter-Bold.ttf") |>
    pull(path) |>
    first()
systemfonts::register_font("Inter Bold", plain = inter_bold)

# Une ligne par désigné et par année : 6 années ont deux lignes.
# Âge = année de désignation - année de naissance, extraite de `lifetime`
# ("1902–1974" ou "Born 1946"). Les groupes, idées ou objets n'ont pas d'âge
# (Apollo 8 a des dates, celles du premier astronaute : groupe exclu aussi).
poy <- tuesdata$clean_table |>
    mutate(
        birth = as.integer(str_extract(lifetime, "\\d{4}")),
        age = year - birth
    )

people <- poy |>
    filter(gender %in% c("Man", "Woman"))

# Contrôles : 78 hommes (âge médian 58 ans), 8 femmes (39,5 ans), 20 groupes.
# On compte des désignations : une personne désignée deux fois compte deux fois.
# Petits effectifs côté femmes : un constat, pas un résultat statistique.
people |>
    summarise(
        n = n(),
        na_age = sum(is.na(age)),
        median = median(age),
        under_40 = sum(age < 40),
        min = min(age),
        max = max(age),
        .by = gender
    )
poy |>
    count(gender)


## Pyramide des âges ----

# Tranches de 5 ans. Dans chaque tranche, les points s'alignent sur deux
# rangées, du centre vers l'extérieur, par âge croissant : hommes à gauche,
# femmes à droite. Une colonne vide au centre porte les âges.
bin_width <- 5
centre_gap <- 1.3

dots <- people |>
    mutate(
        bin = age %/% bin_width * bin_width,
        side = if_else(gender == "Man", -1, 1)
    ) |>
    arrange(gender, bin, age, year) |>
    mutate(
        rank = row_number() - 1,
        x = side * (centre_gap + rank %/% 2 + 0.5),
        y = bin + bin_width * (1 + 2 * (rank %% 2)) / 4,
        .by = c(gender, bin)
    )

age_breaks <- seq(15, 85, bin_width)
max_x <- max(abs(dots$x)) + 0.5
# Marge extérieure pour les libellés des médianes, hors des points
lim_x <- max_x + 4.5

# Âge médian de chaque côté, en repère discret
medians <- people |>
    summarise(age = median(age), n = n(), .by = gender) |>
    mutate(
        side = if_else(gender == "Man", -1, 1),
        label = paste0(
            "médiane : ",
            format(age, decimal.mark = ",", drop0trailing = TRUE),
            " ans"
        )
    )

# En-têtes : effectifs de chaque côté
headers <- medians |>
    mutate(
        label = paste(if_else(gender == "Man", "Hommes", "Femmes"), n),
        x = side * (centre_gap + 0.2)
    )

# Les extrêmes, nommés : la plus jeune (16 ans) et les deux plus âgés (81 ans)
name_fr <- c("John XXIII" = "Jean XXIII")
extremes <- bind_rows(
    dots |> slice_min(age, with_ties = TRUE),
    dots |> slice_max(age, with_ties = TRUE)
) |>
    mutate(
        label = paste0(
            coalesce(name_fr[name], name),
            ", ",
            age,
            " ans (",
            year,
            ")"
        ),
        label_x = x + side * 0.8
    )

gender_colours <- c("Man" = "grey35", "Woman" = "#D95F02")

ggplot(dots, aes(x = x, y = y)) +
    annotate(
        "segment",
        x = -lim_x,
        xend = lim_x,
        y = age_breaks,
        yend = age_breaks,
        colour = "grey90",
        linewidth = 0.3
    ) +
    annotate(
        "text",
        x = 0,
        y = age_breaks,
        label = age_breaks,
        family = "Inter",
        size = 3.6,
        colour = "grey45"
    ) +
    geom_segment(
        data = medians,
        aes(
            x = side * centre_gap,
            xend = side * lim_x,
            y = age,
            yend = age,
            colour = gender
        ),
        linetype = "dashed",
        linewidth = 0.4
    ) +
    geom_text(
        data = medians,
        aes(
            x = side * lim_x,
            y = age,
            label = label,
            colour = gender,
            hjust = if_else(side < 0, 0, 1)
        ),
        family = "Inter",
        size = 3.4,
        vjust = -0.6
    ) +
    geom_point(
        aes(fill = gender),
        shape = 21,
        colour = "white",
        size = 6,
        stroke = 0.6
    ) +
    geom_text(
        data = headers,
        aes(
            x = x,
            y = max(age_breaks) + 4,
            label = label,
            colour = gender,
            hjust = if_else(side < 0, 1, 0)
        ),
        family = "Inter Bold",
        size = 5.5
    ) +
    geom_text(
        data = extremes,
        aes(
            x = label_x,
            label = label,
            colour = gender,
            hjust = if_else(side < 0, 1, 0)
        ),
        family = "Inter",
        size = 3.4
    ) +
    annotate(
        "text",
        x = 0,
        y = min(age_breaks) - 4,
        label = "Âge au moment de la désignation.\nNon représentés : 20 groupes, idées ou objets.",
        family = "Inter",
        size = 3.4,
        colour = "grey40",
        lineheight = 1.1
    ) +
    scale_fill_manual(values = gender_colours, guide = "none") +
    scale_colour_manual(values = gender_colours, guide = "none") +
    scale_x_continuous(limits = c(-lim_x, lim_x)) +
    theme_void(base_family = "Inter") +
    theme(
        plot.margin = margin(25, 25, 20, 25),
        plot.background = element_rect(fill = "white", colour = NA)
    )

# Export LinkedIn, portrait 4:5 (1080 x 1350 px). ragg obligatoire : c'est le
# seul périphérique qui voit la police "Inter Bold" enregistrée plus haut.
ggsave(
    here::here("2026", "2026-12-15", "person_of_the_year.png"),
    width = 7.2,
    height = 9,
    dpi = 150,
    device = ragg::agg_png,
    bg = "white"
)
