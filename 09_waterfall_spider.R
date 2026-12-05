# =========================================================
# Semana 4 · Bloque 2 (construir): waterfall, spider y tabla de respuesta
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Ejecuta bloque a bloque. PREDICCIÓN antes de los bloques marcados.
# Debajo de cada resultado importante, un comentario "# ->".

library(dplyr)
library(tidyr)
library(ggplot2)
library(gt)
library(random.cdisc.data)

# Eficacia: ITT y brazo asignado (ARM)
adsl    <- cadsl %>% filter(ITTFL == "Y")
n_brazo <- adsl %>% count(ARM, name = "N")

adrs <- cadrs
adtr <- cadtr

# Mejor respuesta global (BOR) de cada paciente
best <- adrs %>%
  filter(PARAMCD == "BESRSPI") %>%
  select(USUBJID, ARM, AVALC)

bor <- best %>% select(USUBJID, BOR = AVALC)

colores_bor <- c(CR = "#1b7837", PR = "#7fbf7b", SD = "#bdbdbd",
                 PD = "#d6604d", NE = "#878787")

# ---------------------------------------------------------
# PARTE 1. Tabla de respuesta (ENTREGABLE)
# BOR n (%) por brazo, y ORR con su intervalo de confianza del 95 %
# ---------------------------------------------------------
tabla_bor <- best %>%
  count(ARM, AVALC, .drop = FALSE) %>%          # incluye categorías con 0
  left_join(n_brazo, by = "ARM") %>%
  mutate(valor = paste0(n, " (", sprintf("%.1f", 100 * n / N), "%)"),
         brazo = paste0(ARM, " (N = ", N, ")")) %>%
  select(AVALC, brazo, valor) %>%
  pivot_wider(names_from = brazo, values_from = valor)

tabla_bor

# ORR con IC 95 % exacto (Clopper-Pearson, con binom.test)
orr <- best %>%
  group_by(ARM) %>%
  summarise(n = sum(AVALC %in% c("CR", "PR")), .groups = "drop") %>%
  left_join(n_brazo, by = "ARM") %>%
  rowwise() %>%
  mutate(ic_inf = 100 * binom.test(n, N)$conf.int[1],
         ic_sup = 100 * binom.test(n, N)$conf.int[2]) %>%
  ungroup() %>%
  mutate(ORR = sprintf("%d (%.1f%%) [95%% CI %.1f-%.1f]",
                       n, 100 * n / N, ic_inf, ic_sup))

orr %>% select(ARM, ORR)

tabla_bor %>%
  gt() %>%
  cols_label(AVALC = "Best overall response") %>%
  tab_header(title = "Best overall response (RECIST 1.1, investigator)",
             subtitle = "ITT population, by randomised arm") %>%
  tab_source_note("ORR (CR + PR): see orr table. Synthetic data.") %>%
  gtsave("output/tabla_respuesta.html")
# -> ORR 94,8-99,3 % por brazo, IC estrechos; ninguna PD ni NE como BOR

# ---------------------------------------------------------
# PARTE 2. Waterfall (ENTREGABLE)
# Una barra por paciente = mejor cambio % de la suma de diámetros
# Solo pacientes con enfermedad medible en la basal (BMEASIFL = Y)
# PREDICCIÓN: si los datos fueran coherentes, ¿de qué color deberían ser
# las barras por encima de -30 %?
# ---------------------------------------------------------
waterfall <- adtr %>%
  filter(PARAMCD == "SLDINV", DTYPE == "MINIMUM", BMEASIFL == "Y") %>%
  select(USUBJID, ARM, PCHG) %>%
  left_join(bor, by = "USUBJID") %>%
  group_by(ARM) %>%
  arrange(desc(PCHG), .by_group = TRUE) %>%     # de mayor a menor
  mutate(orden = row_number()) %>%
  ungroup()

nrow(waterfall)

ggplot(waterfall, aes(x = orden, y = PCHG, fill = BOR)) +
  geom_col(width = 0.9) +
  geom_hline(yintercept = c(-30, 20), linetype = "dashed") +
  facet_wrap(~ ARM, scales = "free_x") +
  scale_fill_manual(values = colores_bor, drop = FALSE) +
  labs(title = "Best percentage change from baseline in sum of target lesion diameters",
       x = "Patients", y = "Best % change from baseline", fill = "BOR") +
  theme_minimal() +
  theme(axis.text.x = element_blank(), axis.ticks.x = element_blank())

ggsave("output/waterfall.png", width = 10, height = 5)

# -> Waterfall: 203 pacientes. CR/PR en todo el rango, incluso > +20 %; ninguna barra a -100 %.

# ---------------------------------------------------------
# PARTE 3. Spider plot (ENTREGABLE)
# Una línea por paciente: % de cambio en cada visita
# Se excluye el registro derivado (DTYPE = "MINIMUM") y el screening
# ---------------------------------------------------------
spider <- adtr %>%
  filter(PARAMCD == "SLDINV",
         BMEASIFL == "Y",
         !(DTYPE %in% "MINIMUM"),
         AVISIT != "SCREENING") %>%
  mutate(PCHG  = if_else(AVISIT == "BASELINE", 0, PCHG),   # la basal es el 0
         AVISIT = droplevels(AVISIT)) %>%
  left_join(bor, by = "USUBJID")

ggplot(spider, aes(x = AVISIT, y = PCHG, group = USUBJID, colour = BOR)) +
  geom_line(alpha = 0.4) +
  geom_hline(yintercept = c(-30, 20), linetype = "dashed") +
  facet_wrap(~ ARM) +
  scale_colour_manual(values = colores_bor, drop = FALSE) +
  labs(title = "Percentage change from baseline in sum of target lesion diameters",
       x = "Visit", y = "% change from baseline", colour = "BOR") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("output/spider.png", width = 10, height = 5)

# -> Spider: trayectorias en zigzag sin lógica clínica; CR hasta +150 %.