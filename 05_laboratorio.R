# =========================================================
# Semana 3 · Bloque 1 (arrancar): laboratorio
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Cómo usarlo: ejecuta bloque a bloque con Ctrl + Enter.
# Antes de cada bloque marcado con "PREDICCIÓN", escribe qué esperas.
# Debajo de cada resultado importante, apunta un comentario "# ->".

library(dplyr)
library(ggplot2)
library(random.cdisc.data)

adsl <- cadsl %>% filter(SAFFL == "Y")
adlb <- cadlb

n_brazo <- adsl %>% count(ACTARM, name = "N")

# ---------------------------------------------------------
# PARTE 1. Estructura de ADLB
# ---------------------------------------------------------
names(adlb)

# Qué analitos (parámetros) hay
count(adlb, PARAMCD, PARAM)
#Tenemos 3 analitos: ALT, GRP, IGA; 2800 filas de cada uno.

# Qué visitas hay
count(adlb, AVISIT)
# Tenemos 7 visitas: SCR, Baseline, Week1, 2, 3, 4, 5. 1200 filas cada uno.

# PREDICCIÓN: ADLB debería tener una fila por paciente, parámetro y visita.
# ¿Hay combinaciones repetidas? (si sale 0, no hay duplicados)
adlb %>%
  count(USUBJID, PARAMCD, AVISIT) %>%
  filter(n > 1) %>%
  nrow()
#0 duplicados. 

# ---------------------------------------------------------
# PARTE 2. Un paciente: valor, basal y cambio
# Si PARAMCD no se llama "ALT", cámbialo por el código que veas en la parte 1
# ---------------------------------------------------------
paciente <- adsl$USUBJID[1]

adlb %>%
  filter(USUBJID == paciente, PARAMCD == "ALT") %>%
  select(USUBJID, PARAMCD, AVISIT, AVAL, BASE, CHG, ANRIND)

# Comprobación: ¿CHG = AVAL - BASE en todas las filas?
# PREDICCIÓN: ¿cuántas filas no cumplirán la fórmula?
adlb %>%
  mutate(dif = CHG - (AVAL - BASE)) %>%
  filter(!is.na(dif), abs(dif) > 0.001) %>%
  nrow()
# 0, en todas las filas está bien derivado el CHG.

# ---------------------------------------------------------
# PARTE 3. Valores fuera de rango
# ---------------------------------------------------------
# Indicador de rango normal (LOW / NORMAL / HIGH), por parámetro
count(adlb, PARAMCD, ANRIND)
# ALT-LOW 374,  ALT-NORMAL 2426, CRP-HIGH 432, CRP-LOW 436, CRP-NORMAL 1932, IGA-HIGH 403, IGA-NORMAL 2397

# PREDICCIÓN: ¿qué % de pacientes tendrá al menos un CRP alto
# después de la basal? ¿Entre cuánto divides?
adlb %>%
  filter(PARAMCD == "CRP",
         ANRIND == "HIGH",
         !AVISIT %in% c("SCREENING", "BASELINE")) %>%   # solo post-basal
  distinct(USUBJID, ACTARM) %>%
  count(ACTARM, name = "n") %>%
  left_join(n_brazo, by = "ACTARM") %>%
  mutate(pct = round(100 * n / N, 1))
# CRP alta post-basal: Drug X 79/134=59%; Placebo 73/134=54.5%; Combination 67/132=50.8%

# ---------------------------------------------------------
# PARTE 4. Gráfico de evolución: cambio medio de ALT por brazo y visita
# PREDICCIÓN: ¿esperas que ALT suba más en algún brazo?
# ---------------------------------------------------------
alt_media <- adlb %>%
  filter(PARAMCD == "ALT", AVISIT != "SCREENING") %>%
  group_by(ACTARM, AVISIT) %>%
  summarise(cambio_medio = mean(CHG, na.rm = TRUE), .groups = "drop")

alt_media

ggplot(alt_media,
       aes(x = AVISIT, y = cambio_medio, colour = ACTARM, group = ACTARM)) +
  geom_line() +
  geom_point() +
  geom_hline(yintercept = 0, linetype = "dashed") +   # línea de "sin cambio"
  labs(title = "Mean change from baseline in ALT",
       x = "Visit", y = "Mean change from baseline", colour = "Arm") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/alt_change_from_baseline.png", width = 8, height = 5)
# -> Cambio medio de ALT entre -2.9 y +1.5 U/L: sin relevancia clínica ni patrón entre brazos.

# PENDIENTE: ¿valores de laboratorio con fecha posterior a la muerte?
# Cruzar ADTM de ADLB con DTHDT de ADSL.