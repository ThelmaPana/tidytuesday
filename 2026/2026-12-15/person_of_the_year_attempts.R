library(tidyverse)
library(sf)
library(rnaturalearth)
library(cowplot)

# Time magazine Person of the Year, 1927-2026: the six figures tried before
# the age pyramid (person_of_the_year.R), kept for a LinkedIn carousel.
# Each one is exported as PNG, portrait 4:5 (1080 x 1350 px).

# cowplot mesure les textes sur un périphérique nul : ragg connaît la police
# Inter, contrairement au pdf par défaut
set_null_device("agg")

tuesdata <- tidytuesdayR::tt_load(2026, week = 50)

type_fr <- c(
    "Man" = "Homme",
    "Woman" = "Femme",
    "Group, idea or object" = "Groupe, idée ou objet"
)

# Rôle et pays de chaque désignation, codés à la main à partir de la colonne
# `notes` (pas des variables de la source).
# - Rôle : head = chef d'État ou de gouvernement ; politics = autre
#   responsable politique, militaire ou judiciaire ; society = société,
#   culture et religion ; science = science, santé et exploration ;
#   business = affaires et technologie.
# - Pays : pays où s'exerce le rôle au moment de la désignation (code ISO).
#   URSS placée sur la Russie, Allemagne de l'Ouest sur l'Allemagne, papes
#   sur le Vatican. NA pour les désignations sans pays ou à plusieurs pays.
coding <- tribble(
    ~year , ~name                           , ~role      , ~iso3 ,
     1927 , "Charles Lindbergh"             , "science"  , "USA" ,
     1928 , "Walter Chrysler"               , "business" , "USA" ,
     1929 , "Owen D. Young"                 , "politics" , "USA" ,
     1930 , "Mahatma Gandhi"                , "society"  , "IND" ,
     1931 , "Pierre Laval"                  , "head"     , "FRA" ,
     1932 , "Franklin D. Roosevelt"         , "head"     , "USA" ,
     1933 , "Hugh S. Johnson"               , "politics" , "USA" ,
     1934 , "Franklin D. Roosevelt"         , "head"     , "USA" ,
     1935 , "Haile Selassie"                , "head"     , "ETH" ,
     1936 , "Wallis Simpson"                , "society"  , "GBR" ,
     1937 , "Chiang Kai-shek"               , "head"     , "CHN" ,
     1937 , "Soong Mei-ling"                , "politics" , "CHN" ,
     1938 , "Adolf Hitler"                  , "head"     , "DEU" ,
     1939 , "Joseph Stalin"                 , "head"     , "RUS" ,
     1940 , "Winston Churchill"             , "head"     , "GBR" ,
     1941 , "Franklin D. Roosevelt"         , "head"     , "USA" ,
     1942 , "Joseph Stalin"                 , "head"     , "RUS" ,
     1943 , "George C. Marshall"            , "politics" , "USA" ,
     1944 , "Dwight D. Eisenhower"          , "politics" , "USA" ,
     1945 , "Harry S. Truman"               , "head"     , "USA" ,
     1946 , "James F. Byrnes"               , "politics" , "USA" ,
     1947 , "George C. Marshall"            , "politics" , "USA" ,
     1948 , "Harry S. Truman"               , "head"     , "USA" ,
     1949 , "Winston Churchill"             , "head"     , "GBR" ,
     1950 , "The American fighting-man"     , "politics" , "USA" ,
     1951 , "Mohammad Mosaddegh"            , "head"     , "IRN" ,
     1952 , "Elizabeth II"                  , "head"     , "GBR" ,
     1953 , "Konrad Adenauer"               , "head"     , "DEU" ,
     1954 , "John Foster Dulles"            , "politics" , "USA" ,
     1955 , "Harlow Curtice"                , "business" , "USA" ,
     1956 , "The Hungarian freedom fighter" , "society"  , "HUN" ,
     1957 , "Nikita Khrushchev"             , "head"     , "RUS" ,
     1958 , "Charles de Gaulle"             , "head"     , "FRA" ,
     1959 , "Dwight D. Eisenhower"          , "head"     , "USA" ,
     1960 , "U.S. Scientists"               , "science"  , "USA" ,
     1961 , "John F. Kennedy"               , "head"     , "USA" ,
     1962 , "John XXIII"                    , "society"  , "VAT" ,
     1963 , "Martin Luther King Jr."        , "society"  , "USA" ,
     1964 , "Lyndon B. Johnson"             , "head"     , "USA" ,
     1965 , "William Westmoreland"          , "politics" , "USA" ,
     1966 , "The Inheritor"                 , "society"  , "USA" ,
     1967 , "Lyndon B. Johnson"             , "head"     , "USA" ,
     1968 , "The Apollo 8 astronauts"       , "science"  , "USA" ,
     1969 , "The Middle Americans"          , "society"  , "USA" ,
     1970 , "Willy Brandt"                  , "head"     , "DEU" ,
     1971 , "Richard Nixon"                 , "head"     , "USA" ,
     1972 , "Richard Nixon"                 , "head"     , "USA" ,
     1972 , "Henry Kissinger"               , "politics" , "USA" ,
     1973 , "John Sirica"                   , "politics" , "USA" ,
     1974 , "Faisal"                        , "head"     , "SAU" ,
     1975 , "American women"                , "society"  , "USA" ,
     1976 , "Jimmy Carter"                  , "head"     , "USA" ,
     1977 , "Anwar Sadat"                   , "head"     , "EGY" ,
     1978 , "Deng Xiaoping"                 , "head"     , "CHN" ,
     1979 , "Ruhollah Khomeini"             , "head"     , "IRN" ,
     1980 , "Ronald Reagan"                 , "head"     , "USA" ,
     1981 , "Lech Wałęsa"                 , "society"  , "POL" ,
     1982 , "The Computer"                  , "business" , NA    ,
     1983 , "Ronald Reagan"                 , "head"     , "USA" ,
     1983 , "Yuri Andropov"                 , "head"     , "RUS" ,
     1984 , "Peter Ueberroth"               , "business" , "USA" ,
     1985 , "Deng Xiaoping"                 , "head"     , "CHN" ,
     1986 , "Corazon Aquino"                , "head"     , "PHL" ,
     1987 , "Mikhail Gorbachev"             , "head"     , "RUS" ,
     1988 , "The Endangered Earth"          , "society"  , NA    ,
     1989 , "Mikhail Gorbachev"             , "head"     , "RUS" ,
     1990 , "George H. W. Bush"             , "head"     , "USA" ,
     1991 , "Ted Turner"                    , "business" , "USA" ,
     1992 , "Bill Clinton"                  , "head"     , "USA" ,
     1993 , "The Peacemakers"               , "head"     , NA    ,
     1994 , "John Paul II"                  , "society"  , "VAT" ,
     1995 , "Newt Gingrich"                 , "politics" , "USA" ,
     1996 , "David Ho"                      , "science"  , "USA" ,
     1997 , "Andrew Grove"                  , "business" , "USA" ,
     1998 , "Bill Clinton"                  , "head"     , "USA" ,
     1998 , "Ken Starr"                     , "politics" , "USA" ,
     1999 , "Jeff Bezos"                    , "business" , "USA" ,
     2000 , "George W. Bush"                , "head"     , "USA" ,
     2001 , "Rudy Giuliani"                 , "politics" , "USA" ,
     2002 , "The Whistleblowers"            , "society"  , "USA" ,
     2003 , "The American soldier"          , "politics" , "USA" ,
     2004 , "George W. Bush"                , "head"     , "USA" ,
     2005 , "The Good Samaritans"           , "society"  , NA    ,
     2006 , "You"                           , "business" , NA    ,
     2007 , "Vladimir Putin"                , "head"     , "RUS" ,
     2008 , "Barack Obama"                  , "head"     , "USA" ,
     2009 , "Ben Bernanke"                  , "politics" , "USA" ,
     2010 , "Mark Zuckerberg"               , "business" , "USA" ,
     2011 , "The Protester"                 , "society"  , NA    ,
     2012 , "Barack Obama"                  , "head"     , "USA" ,
     2013 , "Francis"                       , "society"  , "VAT" ,
     2014 , "Ebola fighters"                , "science"  , NA    ,
     2015 , "Angela Merkel"                 , "head"     , "DEU" ,
     2016 , "Donald Trump"                  , "head"     , "USA" ,
     2017 , "The Silence Breakers"          , "society"  , "USA" ,
     2018 , "The Guardians"                 , "society"  , NA    ,
     2019 , "Greta Thunberg"                , "society"  , "SWE" ,
     2020 , "Joe Biden"                     , "head"     , "USA" ,
     2020 , "Kamala Harris"                 , "politics" , "USA" ,
     2021 , "Elon Musk"                     , "business" , "USA" ,
     2022 , "Volodymyr Zelenskyy"           , "head"     , "UKR" ,
     2022 , "The Spirit of Ukraine"         , "society"  , "UKR" ,
     2023 , "Taylor Swift"                  , "society"  , "USA" ,
     2024 , "Donald Trump"                  , "head"     , "USA" ,
     2025 , "The Architects of AI"          , "business" , "USA" ,
     2026 , "Dario Amodei"                  , "business" , "USA"
)

role_fr <- c(
    "head" = "Chef d'État ou de gouvernement",
    "politics" = "Autre responsable politique, militaire ou judiciaire",
    "society" = "Société, culture et religion",
    "science" = "Science, santé et exploration",
    "business" = "Affaires et technologie"
)

# Une ligne par désigné et par année : 6 années ont deux lignes
poy <- tuesdata$clean_table |>
    left_join(coding, by = c("year", "name")) |>
    mutate(
        type = factor(type_fr[gender], levels = type_fr),
        role = factor(role_fr[role], levels = role_fr),
        birth = as.integer(str_extract(lifetime, "\\d{4}")),
        age = year - birth
    )

# Contrôles : 106 lignes, toutes codées (rôle) ; 8 sans pays
poy |>
    summarise(n = n(), na_role = sum(is.na(role)), na_iso3 = sum(is.na(iso3)))

save_attempt <- function(plot, file) {
    ggsave(
        here::here("2026", "2026-12-15", file),
        plot,
        width = 7.2,
        height = 9,
        dpi = 150,
        device = ragg::agg_png,
        bg = "white"
    )
}


## Essai 1 : un siècle en 100 cases ----

# Une case par année, une ligne par décennie. Les années avec deux désignés
# ont une case coupée en diagonale.
corners <- list(
    full = tibble(dx = c(0, 1, 1, 0), dy = c(0, 0, 1, 1)),
    first = tibble(dx = c(0, 1, 0), dy = c(0, 1, 1)),
    second = tibble(dx = c(0, 1, 1), dy = c(0, 0, 1))
)

tiles <- poy |>
    mutate(
        col = year %% 10,
        row = year %/% 10 * 10,
        n_named = n(),
        rank = row_number(),
        part = case_when(
            n_named == 1 ~ "full",
            rank == 1 ~ "first",
            .default = "second"
        ),
        .by = year
    ) |>
    mutate(id = row_number(), shape = corners[part]) |>
    unnest(shape) |>
    mutate(x = col + dx, y = -row / 10 - dy)

year_labels <- poy |>
    distinct(year) |>
    mutate(x = year %% 10 + 0.5, y = -(year %/% 10) - 0.5)

grid_colours <- c(
    "Homme" = "grey75",
    "Femme" = "#D95F02",
    "Groupe, idée ou objet" = "#1B9E77"
)

fig_grid <- ggplot(tiles, aes(x = x, y = y)) +
    geom_polygon(
        aes(group = id, fill = type),
        colour = "white",
        linewidth = 1.2
    ) +
    geom_text(
        data = year_labels,
        aes(label = year),
        family = "Inter",
        size = 3,
        colour = "grey20"
    ) +
    scale_fill_manual(values = grid_colours, breaks = names(grid_colours)) +
    coord_equal(expand = FALSE) +
    labs(fill = NULL) +
    theme_void(base_family = "Inter", base_size = 14) +
    theme(
        legend.position = "top",
        plot.margin = margin(20, 20, 20, 20)
    )
save_attempt(fig_grid, "essai_1_grille.png")


## Essai 2 : lignes de vie ----

# Une ligne par personne, de la naissance au décès (ou à 2026), à la hauteur
# de l'année de désignation : les désignations tombent sur la diagonale.
lives <- poy |>
    filter(gender %in% c("Man", "Woman")) |>
    mutate(
        death = coalesce(
            as.integer(str_extract(lifetime, "(?<=–)\\d{4}")),
            2026L
        ),
        y = year + (row_number() - (n() + 1) / 2) * 0.6,
        .by = year
    )

age_guides <- tibble(age = c(25, 50, 75))

fig_lives <- ggplot(lives) +
    geom_segment(
        data = age_guides,
        aes(x = 1927 - age, xend = 2026 - age, y = 1927, yend = 2026),
        colour = "grey80",
        linetype = "dashed"
    ) +
    geom_text(
        data = age_guides,
        aes(x = 1927 - age, y = 1924, label = paste(age, "ans")),
        family = "Inter",
        size = 3.2,
        colour = "grey50"
    ) +
    geom_segment(
        aes(x = birth, xend = death, y = y, yend = y, colour = type),
        linewidth = 0.6
    ) +
    geom_point(aes(x = year, y = y, colour = type), size = 1.8) +
    scale_colour_manual(values = c("Homme" = "grey55", "Femme" = "#D95F02")) +
    scale_x_continuous(breaks = seq(1860, 2020, 20)) +
    scale_y_reverse(breaks = seq(1930, 2020, 10)) +
    labs(x = NULL, y = "Année de désignation", colour = NULL) +
    theme_minimal(base_family = "Inter", base_size = 14) +
    theme(legend.position = "top", panel.grid.minor = element_blank())
save_attempt(fig_lives, "essai_2_lignes_de_vie.png")


## Essai 3 : le fil des rôles ----

# Une ligne par année, une colonne par rôle ; un fil relie les désignés
# d'une année à l'autre.
thread_dots <- poy |>
    mutate(x = as.integer(role)) |>
    # 1983 : deux chefs d'État la même année, décalés
    mutate(
        x = x + (row_number() - (n() + 1) / 2) * 0.3 * (n_distinct(x) == 1),
        .by = year
    ) |>
    arrange(year, x)

role_short <- c(
    "Chef d'État\nou de\ngouvernement",
    "Politique,\narmée,\njustice",
    "Société,\nculture,\nreligion",
    "Science,\nsanté,\nexploration",
    "Affaires\net tech"
)
role_counts <- poy |>
    count(role, .drop = FALSE) |>
    pull(n)

role_colours <- setNames(
    c("grey35", RColorBrewer::brewer.pal(5, "Dark2")[2:5]),
    role_fr
)

# Fil lissé : une courbe en S entre deux désignés successifs
thread <- thread_dots |>
    transmute(x0 = x, y0 = year, x1 = lead(x), y1 = lead(year)) |>
    drop_na() |>
    mutate(step = row_number()) |>
    cross_join(tibble(t = seq(0, 1, length.out = 40))) |>
    mutate(
        s = (plogis((t - 0.5) * 10) - plogis(-5)) / (plogis(5) - plogis(-5)),
        x = x0 + (x1 - x0) * s,
        y = y0 + (y1 - y0) * t
    )

fig_thread <- ggplot(thread_dots, aes(x = x, y = year)) +
    geom_path(
        data = thread,
        aes(y = y, group = step),
        colour = "grey60",
        linewidth = 0.35
    ) +
    geom_point(
        aes(
            colour = role,
            fill = if_else(gender == "Group, idea or object", "Groupe", role)
        ),
        shape = 21,
        size = 2.6,
        stroke = 0.9
    ) +
    scale_x_continuous(
        breaks = seq_along(role_fr),
        labels = paste0(role_short, "\n\n", role_counts),
        position = "top",
        expand = expansion(add = 0.45)
    ) +
    scale_y_reverse(breaks = seq(1930, 2020, 10), expand = expansion(add = 2)) +
    scale_colour_manual(values = role_colours, guide = "none") +
    scale_fill_manual(
        values = c(role_colours, "Groupe" = "white"),
        breaks = "Groupe",
        labels = "Groupe, idée ou objet (point creux)",
        name = NULL
    ) +
    guides(fill = guide_legend(override.aes = list(colour = "grey35"))) +
    labs(x = NULL, y = NULL) +
    theme_minimal(base_family = "Inter", base_size = 13) +
    theme(
        legend.position = "bottom",
        panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        panel.grid.major.y = element_line(colour = "grey93"),
        axis.text.x.top = element_text(colour = "grey20", vjust = 0),
        axis.text.y = element_text(colour = "grey50"),
        plot.margin = margin(20, 20, 15, 15)
    )
save_attempt(fig_thread, "essai_3_fil_des_roles.png")


## Essai 4 : deux demi-siècles face à face ----

# Une ligne par rôle, un point par désignation : 1927-1976 à gauche,
# 1977-2026 à droite, en grille de 3 rangées à partir du centre.
n_rows <- 3
row_gap <- 1.6

butterfly <- poy |>
    mutate(half = if_else(year < 1977, "left", "right")) |>
    arrange(role, half, if_else(half == "left", -year, year)) |>
    mutate(
        rank = row_number() - 1,
        side = if_else(half == "left", -1, 1),
        x = side * (rank %/% n_rows + 1),
        y = -(as.integer(role) * (n_rows + row_gap)) - rank %% n_rows,
        .by = c(role, half)
    )

role_labels <- butterfly |>
    summarise(
        y = max(y) + 1,
        n_left = sum(half == "left"),
        n_right = sum(half == "right"),
        .by = role
    )
max_x <- max(abs(butterfly$x))

fig_butterfly <- ggplot(butterfly, aes(x = x, y = y)) +
    geom_segment(
        data = role_labels,
        aes(x = 0, xend = 0, y = y - 0.6, yend = y - n_rows - 0.4),
        colour = "grey80"
    ) +
    geom_point(
        aes(
            colour = role,
            fill = if_else(gender == "Group, idea or object", NA, role)
        ),
        shape = 21,
        size = 5,
        stroke = 1.2
    ) +
    geom_text(
        data = role_labels,
        aes(x = 0, y = y, label = role),
        family = "Inter",
        size = 4,
        colour = "grey20",
        vjust = 0
    ) +
    geom_text(
        data = role_labels,
        aes(x = -max_x - 1.2, y = y - 2, label = n_left),
        family = "Inter",
        size = 5,
        colour = "grey40"
    ) +
    geom_text(
        data = role_labels,
        aes(x = max_x + 1.2, y = y - 2, label = n_right),
        family = "Inter",
        size = 5,
        colour = "grey40"
    ) +
    annotate(
        "text",
        x = c(-max_x / 2, max_x / 2),
        y = max(role_labels$y) + 2.5,
        label = c("1927-1976", "1977-2026"),
        family = "Inter",
        size = 5.5,
        colour = "grey20"
    ) +
    annotate(
        "point",
        x = c(-5.5, 1.5),
        y = min(butterfly$y) - 2.5,
        shape = 21,
        size = 5,
        stroke = 1.2,
        colour = "grey35",
        fill = c("grey35", "white")
    ) +
    annotate(
        "text",
        x = c(-4.8, 2.2),
        y = min(butterfly$y) - 2.5,
        label = c("Personne", "Groupe, idée ou objet"),
        family = "Inter",
        size = 4,
        colour = "grey20",
        hjust = 0
    ) +
    scale_colour_manual(values = role_colours, guide = "none") +
    scale_fill_manual(
        values = role_colours,
        guide = "none",
        na.value = "white"
    ) +
    coord_equal(clip = "off") +
    theme_void(base_family = "Inter") +
    theme(plot.margin = margin(30, 30, 30, 30))
save_attempt(fig_butterfly, "essai_4_papillon.png")


## Essai 5 : la spirale du siècle ----

# Un tour par décennie, l'année 0 en haut, le temps tourne dans le sens des
# aiguilles d'une montre en s'éloignant du centre (spirale d'Archimède).
r0 <- 1.5
spiral_xy <- function(t) {
    tibble(
        x = (r0 + t / 10) * sin(2 * pi * t / 10),
        y = (r0 + t / 10) * cos(2 * pi * t / 10)
    )
}

spiral <- spiral_xy(seq(7, 106, by = 0.05))

spiral_dots <- poy |>
    bind_cols(spiral_xy(poy$year - 1920)) |>
    mutate(shift = (row_number() - (n() + 1) / 2) * 0.32, .by = year) |>
    mutate(
        r = sqrt(x^2 + y^2),
        x = x * (r + shift) / r,
        y = y * (r + shift) / r
    )

decades <- tibble(year = seq(1930, 2020, 10)) |>
    bind_cols(spiral_xy(seq(10, 100, 10))) |>
    mutate(x = x - 0.3)

spiral_colours <- c(
    "Homme" = "grey70",
    "Femme" = "#D95F02",
    "Groupe, idée ou objet" = "#1B9E77"
)

fig_spiral <- ggplot(spiral_dots, aes(x = x, y = y)) +
    geom_path(data = spiral, colour = "grey85", linewidth = 0.4) +
    geom_point(
        aes(fill = type),
        shape = 21,
        colour = "white",
        size = 4.2,
        stroke = 0.6
    ) +
    geom_text(
        data = decades,
        aes(label = year),
        family = "Inter",
        size = 3,
        hjust = 1,
        colour = "grey45"
    ) +
    scale_fill_manual(values = spiral_colours, name = NULL) +
    guides(fill = guide_legend(override.aes = list(size = 5))) +
    coord_equal(clip = "off") +
    theme_void(base_family = "Inter", base_size = 14) +
    theme(legend.position = "top", plot.margin = margin(20, 20, 20, 20))
save_attempt(fig_spiral, "essai_5_spirale.png")


## Essai 6 : le monde vu par Time ----

# Un point par désignation sur son pays, carte du monde et zoom sur l'Europe
world <- ne_download(scale = 110, type = "countries", category = "cultural") |>
    filter(ADMIN != "Antarctica")

# Point d'ancrage de chaque pays ; Vatican placé à la main sur Rome
anchors <- world |>
    st_drop_geometry() |>
    transmute(iso3 = ADM0_A3, lon = LABEL_X, lat = LABEL_Y) |>
    add_row(iso3 = "VAT", lon = 12.45, lat = 41.9)

# Globe outline with 1° segments so that edges follow the projection
globe <- st_polygon(list(cbind(
    c(seq(-180, 180, 1), rep(180, 181), seq(180, -180, -1), rep(-180, 181)),
    c(rep(-90, 361), seq(-90, 90, 1), rep(90, 361), seq(90, -90, -1))
))) |>
    st_sfc(crs = 4326)
graticule <- st_graticule(lon = seq(-180, 180, 30), lat = seq(-60, 60, 30))
globe_bbox <- st_bbox(st_transform(globe, "+proj=eqearth"))

# Points d'un même pays en tournesol autour de l'ancrage (femmes au centre,
# puis groupes, puis hommes), écartés quand ils se chevauchent
place_dots <- function(data, crs, gap) {
    anchors_xy <- anchors |>
        st_as_sf(coords = c("lon", "lat"), crs = 4326) |>
        st_transform(crs) |>
        mutate(
            ax = st_coordinates(geometry)[, 1],
            ay = st_coordinates(geometry)[, 2]
        ) |>
        st_drop_geometry()

    dots <- data |>
        left_join(anchors_xy, by = "iso3") |>
        arrange(
            iso3,
            fct_relevel(type, "Femme", "Groupe, idée ou objet"),
            year
        ) |>
        mutate(
            k = row_number() - 1,
            x = ax + gap * 0.55 * sqrt(k) * cos(k * 2.39996),
            y = ay + gap * 0.55 * sqrt(k) * sin(k * 2.39996),
            .by = iso3
        )

    for (i in 1:300) {
        d_x <- outer(dots$x, dots$x, "-")
        d_y <- outer(dots$y, dots$y, "-")
        d <- sqrt(d_x^2 + d_y^2)
        overlap <- pmax(gap - d, 0)
        diag(overlap) <- 0
        push <- overlap / pmax(d, 1) / 2
        dots$x <- dots$x + rowSums(push * d_x) + 0.01 * (dots$ax - dots$x)
        dots$y <- dots$y + rowSums(push * d_y) + 0.01 * (dots$ay - dots$y)
    }
    dots
}

country_fr <- c(
    "CHN" = "Chine",
    "DEU" = "Allemagne",
    "EGY" = "Égypte",
    "ETH" = "Éthiopie",
    "FRA" = "France",
    "GBR" = "Royaume-Uni",
    "HUN" = "Hongrie",
    "IND" = "Inde",
    "IRN" = "Iran",
    "PHL" = "Philippines",
    "POL" = "Pologne",
    "RUS" = "Russie (URSS)",
    "SAU" = "Arabie saoudite",
    "SWE" = "Suède",
    "UKR" = "Ukraine",
    "USA" = "États-Unis",
    "VAT" = "Vatican"
)

# Étiquettes au-dessus des grappes ; les points eux-mêmes sont ajoutés avec
# une étiquette vide pour que ggrepel évite de les recouvrir
country_labels <- function(dots) {
    dots |>
        summarise(n = n(), x = mean(x), y = max(y), .by = iso3) |>
        mutate(label = paste(country_fr[iso3], n)) |>
        bind_rows(dots |> transmute(iso3, x, y, label = ""))
}

map_colours <- c(
    "Homme" = "grey35",
    "Femme" = "#D95F02",
    "Groupe, idée ou objet" = "#1B9E77"
)

europe_lon <- c(-12, 50)
europe_lat <- c(34, 71)
europe_box <- st_polygon(list(cbind(
    c(
        seq(europe_lon[1], europe_lon[2], 1),
        rep(europe_lon[2], diff(europe_lat) + 1),
        seq(europe_lon[2], europe_lon[1], -1),
        rep(europe_lon[1], diff(europe_lat) + 1)
    ),
    c(
        rep(europe_lat[1], diff(europe_lon) + 1),
        seq(europe_lat[1], europe_lat[2], 1),
        rep(europe_lat[2], diff(europe_lon) + 1),
        seq(europe_lat[2], europe_lat[1], -1)
    )
))) |>
    st_sfc(crs = 4326)
europe_codes <- c("FRA", "GBR", "DEU", "VAT", "POL", "HUN", "SWE", "UKR", "RUS")

world_dots <- poy |>
    filter(!is.na(iso3)) |>
    place_dots("+proj=eqearth", gap = 420e3)

no_country <- poy |>
    filter(is.na(iso3)) |>
    mutate(
        x = (row_number() - (n() + 1) / 2) * 420e3 * 1.1,
        y = globe_bbox[["ymin"]] - 1.2e6
    )

map_world <- ggplot() +
    geom_sf(data = globe, fill = "#E4EFF6", colour = NA) +
    geom_sf(data = graticule, colour = "grey75", linewidth = 0.2) +
    geom_sf(data = world, fill = "gray80", colour = "white", linewidth = 0.1) +
    geom_sf(data = europe_box, fill = NA, colour = "grey30", linewidth = 0.4) +
    geom_point(
        data = world_dots,
        aes(x = x, y = y, fill = type),
        shape = 21,
        colour = "white",
        stroke = 0.3,
        size = 2.4
    ) +
    ggrepel::geom_text_repel(
        data = country_labels(world_dots) |> filter(!iso3 %in% europe_codes),
        aes(x = x, y = y, label = label),
        family = "Inter",
        size = 3,
        colour = "grey15",
        nudge_y = 1e6,
        box.padding = 0.5,
        point.padding = 0.3,
        bg.colour = "white",
        bg.r = 0.1,
        min.segment.length = 0.3,
        segment.colour = "grey40",
        seed = 1
    ) +
    geom_point(
        data = no_country,
        aes(x = x, y = y, fill = type),
        shape = 21,
        colour = "white",
        stroke = 0.3,
        size = 2.4
    ) +
    annotate(
        "text",
        x = 0,
        y = globe_bbox[["ymin"]] - 0.45e6,
        label = "Sans pays ou plusieurs pays : 8",
        family = "Inter",
        size = 3,
        colour = "grey15"
    ) +
    coord_sf(
        crs = "+proj=eqearth",
        xlim = globe_bbox[c("xmin", "xmax")],
        ylim = c(globe_bbox[["ymin"]] - 1.6e6, globe_bbox[["ymax"]]),
        default_crs = NULL,
        expand = FALSE
    ) +
    scale_fill_manual(
        values = map_colours,
        breaks = names(map_colours),
        name = NULL
    ) +
    guides(fill = guide_legend(override.aes = list(size = 4))) +
    theme_void(base_family = "Inter", base_size = 12) +
    theme(
        legend.position = "top",
        legend.key.spacing.x = unit(14, "pt"),
        plot.margin = margin(10, 0, 0, 0)
    )

# Zoom : projection équivalente pour l'Europe (LAEA, EPSG:3035), frontières
# au 1:50 millions
europe_crs <- 3035
europe_bbox <- st_bbox(st_transform(europe_box, europe_crs))
world_50 <- ne_download(scale = 50, type = "countries", category = "cultural")

europe_dots <- poy |>
    filter(iso3 %in% europe_codes) |>
    place_dots(europe_crs, gap = 120e3)

map_europe <- ggplot() +
    geom_sf(
        data = world_50,
        fill = "gray80",
        colour = "white",
        linewidth = 0.2
    ) +
    geom_point(
        data = europe_dots,
        aes(x = x, y = y, fill = type),
        shape = 21,
        colour = "white",
        stroke = 0.3,
        size = 3.6
    ) +
    ggrepel::geom_text_repel(
        data = country_labels(europe_dots),
        aes(x = x, y = y, label = label),
        family = "Inter",
        size = 3.5,
        colour = "grey15",
        bg.colour = "white",
        bg.r = 0.12,
        box.padding = 0.7,
        point.padding = 0.4,
        min.segment.length = 0.2,
        segment.colour = "grey40",
        seed = 1
    ) +
    coord_sf(
        crs = europe_crs,
        xlim = europe_bbox[c("xmin", "xmax")],
        ylim = europe_bbox[c("ymin", "ymax")],
        expand = FALSE
    ) +
    scale_fill_manual(values = map_colours, guide = "none") +
    theme_void(base_family = "Inter") +
    theme(
        panel.background = element_rect(fill = "#E4EFF6", colour = "grey30"),
        plot.margin = margin(5, 15, 15, 15)
    )

fig_map <- plot_grid(map_world, map_europe, ncol = 1, rel_heights = c(1, 1.25))
save_attempt(fig_map, "essai_6_carte.png")
