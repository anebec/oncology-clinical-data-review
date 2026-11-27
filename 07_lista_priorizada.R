# =========================================================
# Semana 3 · Bloque 3 (cerrar): lista priorizada de queries y seguimiento
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Tus criterios del miércoles, convertidos en código:
#   1. Grado 4                                  -> prioridad 1
#   2. Normal en la basal y alto en >= 2 visitas -> prioridad 2
#   3. ALT basal poco plausible (< 5 y < 50 % del screening) -> query
# Una fila por paciente, con todos sus motivos juntos.

library(dplyr)
library(tidyr)
library(random.cdisc.data)

adlb <- cadlb
post <- adlb %>%
  filter(!AVISIT %in% c("SCREENING", "BASELINE"))

# ---------------------------------------------------------
# CRITERIO 1. Valores de grado 4 (alto)
# PREDICCIÓN: el miércoles había 222 valores de grado 3-4 en 182 pacientes.
# Solo con grado 4, ¿cuántos pacientes?
# ---------------------------------------------------------
c1 <- post %>%
  filter(ATOXGR == "4") %>%
  group_by(USUBJID, ACTARM, PARAMCD) %>%
  summarise(visitas = paste(AVISIT, collapse = ", "), .groups = "drop") %>%
  mutate(prioridad = 1,
         motivo = paste0(PARAMCD, " CTCAE grade 4 at ", visitas))

n_distinct(c1$USUBJID)
# 74 pacientes con grado 4 post-basal (CRP o IgA)

# ---------------------------------------------------------
# CRITERIO 2. Normal en la basal y alto en 2 o más visitas post-basales
# PREDICCIÓN: el miércoles, 153 pacientes pasaron de NORMAL a HIGH en CRP
# y 188 en IgA. Si exigimos 2 o más visitas, ¿cuántos quedarán?
# ---------------------------------------------------------
c2 <- post %>%
  filter(BNRIND == "NORMAL", ANRIND == "HIGH") %>%
  group_by(USUBJID, ACTARM, PARAMCD) %>%
  summarise(n_visitas = n(), .groups = "drop") %>%
  filter(n_visitas >= 2) %>%
  mutate(prioridad = 2,
         motivo = paste0(PARAMCD, " normal at baseline, high at ",
                         n_visitas, " post-baseline visits"))

n_distinct(c2$USUBJID)
# -> 95 pacientes normales en la basal y altos en >= 2 visitas (CRP o IgA)

# ---------------------------------------------------------
# CRITERIO 3. Queries: ALT basal poco plausible
# ---------------------------------------------------------
c3 <- adlb %>%
  filter(PARAMCD == "ALT", AVISIT %in% c("SCREENING", "BASELINE")) %>%
  select(USUBJID, ACTARM, AVISIT, AVAL) %>%
  pivot_wider(names_from = AVISIT, values_from = AVAL) %>%
  filter(BASELINE < 5, BASELINE / SCREENING < 0.5)

nrow(c3)
#29 queries: ALT basal poco plausible
# ---------------------------------------------------------
# LISTA FINAL: una fila por paciente y tipo
# PREDICCIÓN: ¿cuántos pacientes en seguimiento? ¿Mucho menos que 182?
# ---------------------------------------------------------
seguimiento <- bind_rows(c1, c2) %>%
  group_by(USUBJID, ACTARM) %>%
  summarise(prioridad = min(prioridad),               # se queda con la más alta
            motivo    = paste(motivo, collapse = "; "),
            .groups   = "drop") %>%
  mutate(tipo = "Clinical follow-up")

queries <- c3 %>%
  transmute(USUBJID, ACTARM,
            prioridad = 1,
            motivo = paste0("ALT baseline ", round(BASELINE, 1),
                            " U/L vs screening ", round(SCREENING, 1),
                            " U/L: confirm baseline value"),
            tipo = "Query")

lista_final <- bind_rows(queries, seguimiento) %>%
  arrange(tipo, prioridad, USUBJID)

nrow(lista_final) #166 filas (29 queries + 137 pacientes seguimiento)
count(lista_final, tipo, prioridad) #74 clinical follow up prioridad 1 (de los cuales 32 también son prioridad 2); 63 prioridad 2 y 29 queries.
head(lista_final, 10)

write.csv(lista_final, "output/lista_priorizada_laboratorio.csv", row.names = FALSE)

sum(unique(c2$USUBJID) %in% c1$USUBJID)
