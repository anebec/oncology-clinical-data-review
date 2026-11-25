# =========================================================
# Semana 3 · Bloque 2 (construir): lista de pacientes para query/seguimiento
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Ejecuta bloque a bloque. PREDICCIÓN antes de los bloques marcados.
# Debajo de cada resultado importante, un comentario "# ->".

library(dplyr)
library(random.cdisc.data)

adsl <- cadsl %>% filter(SAFFL == "Y")
adlb <- cadlb

# Solo valores post-basales
post <- adlb %>%
  filter(!AVISIT %in% c("SCREENING", "BASELINE"))

# ---------------------------------------------------------
# PARTE 1. Grado CTCAE de laboratorio
# Los valores negativos suelen indicar toxicidad por valor BAJO
# y los positivos por valor ALTO.
# PREDICCIÓN: ¿qué grados esperas ver en ALT, sabiendo que no hay ningún ALT alto?
# ---------------------------------------------------------
count(adlb, PARAMCD, ATOXGR)
#

# HALLAZGO: ALT con grados CTCAE negativos (374 valores, 151 de grado -3/-4).
# CTCAE no gradúa ALT bajo -> error sistemático de derivación de ATOXGR.
# CRP e IgA no tienen escala CTCAE: sus grados no son interpretables.

# Pacientes con algún valor post-basal de grado 3 o 4 (alto o bajo)
# (ajusta los valores si en el count de arriba se escriben distinto)
grado_alto <- post %>%
  filter(ATOXGR %in% c("3", "4")) %>%
  select(USUBJID, ACTARM, PARAMCD, AVISIT, AVAL, ANRLO, ANRHI, BTOXGR, ATOXGR)

nrow(grado_alto)
n_distinct(grado_alto$USUBJID)
# -> 222 valores de grado 3-4 alto en 182 pacientes (45 % de 400)

# ---------------------------------------------------------
# PARTE 2. Empeoramiento respecto a la basal (shift)
# De NORMAL en la basal a HIGH después: lo que cambió con el tratamiento
# PREDICCIÓN: ¿cuántos pacientes pasarán de NORMAL a HIGH en CRP?
# ---------------------------------------------------------
count(post, PARAMCD, BNRIND, ANRIND)

shift_alto <- post %>%
  filter(BNRIND == "NORMAL", ANRIND == "HIGH") %>%
  distinct(USUBJID, ACTARM, PARAMCD)

count(shift_alto, PARAMCD, ACTARM)
# -> CRP NORMAL->HIGH: 153 pacientes (207 valores); IgA: 188 pacientes

# ---------------------------------------------------------
# PARTE 3. Basal poco plausible (como el paciente id-128)
# ALT basal muy distinto del screening
# PREDICCIÓN: ¿cuántos pacientes tendrán un ALT basal menos de la mitad
# que el de screening?
# ---------------------------------------------------------
alt_scr_bl <- adlb %>%
  filter(PARAMCD == "ALT", AVISIT %in% c("SCREENING", "BASELINE")) %>%
  select(USUBJID, ACTARM, AVISIT, AVAL) %>%
  tidyr::pivot_wider(names_from = AVISIT, values_from = AVAL) %>%
  mutate(ratio = BASELINE / SCREENING)

basal_rara <- alt_scr_bl %>%
  filter(ratio < 0.5, BASELINE < 5)

nrow(basal_rara)
head(basal_rara)
#29 pacientes con ALT basal < 50 % del screening y <5 en baseline

# ---------------------------------------------------------
# PARTE 4. ¿Datos de laboratorio después de la muerte? (pendiente del lunes)
# PREDICCIÓN: ¿cuántos esperas?
# ---------------------------------------------------------
lab_tras_muerte <- adlb %>%
  filter(!is.na(DTHDT), as.Date(ADTM) > DTHDT) %>%
  select(USUBJID, ACTARM, PARAMCD, AVISIT, ADTM, DTHDT)

nrow(lab_tras_muerte)
# 0 pacientes con lab después de muerte

# ---------------------------------------------------------
# PARTE 5. Lista de pacientes para query o seguimiento (ENTREGABLE)
# Una fila por paciente y motivo
# ---------------------------------------------------------
lista_query <- bind_rows(
  grado_alto %>%
    transmute(USUBJID, ACTARM,
              tipo   = "Seguimiento clínico",
              motivo = paste0(PARAMCD, " CTCAE grade ", ATOXGR, " at ", AVISIT,
                              " (value ", round(AVAL, 1), ")")),
  basal_rara %>%
    transmute(USUBJID, ACTARM,
              tipo   = "Query",
              motivo = paste0("ALT baseline ", round(BASELINE, 1),
                              " vs screening ", round(SCREENING, 1),
                              ": confirm baseline value")),
  lab_tras_muerte %>%
    transmute(USUBJID, ACTARM,
              tipo   = "Query",
              motivo = paste0(PARAMCD, " recorded after date of death"))
) %>%
  arrange(tipo, USUBJID)

nrow(lista_query) 
count(lista_query, tipo)
head(lista_query, 15)
#251 queries: 29 queries como tal 222 seguimiento clínico.

write.csv(lista_query, "output/lista_queries_laboratorio.csv", row.names = FALSE)
