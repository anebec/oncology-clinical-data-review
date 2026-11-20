# =========================================================
# Semana 2 · Bloque 2 (construir): tabla resumen de AEs y listado
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Cómo usarlo: ejecuta bloque a bloque con Ctrl + Enter.
# Antes de cada bloque marcado con "PREDICCIÓN", escribe qué esperas.

library(dplyr)
library(tidyr)
library(gt)
library(random.cdisc.data)

adsl <- cadsl %>% filter(SAFFL == "Y")
teae <- cadae %>% filter(TRTEMFL == "Y")

n_brazo <- adsl %>% count(ACTARM, name = "N")

# ---------------------------------------------------------
# PARTE 1. Comprobación pendiente: ¿serio y grado son coherentes?
# PREDICCIÓN: ¿cuántos AEs de grado 5 deberían ser NO serios?
# ¿y qué esperas en los de grado 1?
# ---------------------------------------------------------
count(teae, AETOXGR, AESER)

# Un AE de grado 5 debe ser serio por criterio de muerte (AESDTH = "Y")
teae %>%
  filter(AETOXGR == "5") %>%
  count(AESER, AESDTH)

# HALLAZGO: grado 5 coherente (361 serios, AESDTH = Y).
# Grados 3-4: 0 de 560 serios. Grados 1-2: 425 de 1013 serios.
# Patrón invertido, sin sentido clínico -> seriedad no interpretable.

# ---------------------------------------------------------
# PARTE 2. Una función para no repetir código
# Hace lo mismo que el lunes (pacientes con >= 1 AE / N del brazo),
# pero para cualquier grupo de AEs que le pases.
# ---------------------------------------------------------
fila_tabla <- function(datos, etiqueta) {
  datos %>%
    distinct(USUBJID, ACTARM) %>%                 # una fila por paciente
    count(ACTARM, name = "n") %>%
    right_join(n_brazo, by = "ACTARM") %>%        # mantiene brazos con 0
    mutate(
      n         = coalesce(n, 0L),                # NA -> 0
      valor     = paste0(n, " (", round(100 * n / N, 1), "%)"),
      brazo     = paste0(ACTARM, " (N = ", N, ")"),
      categoria = etiqueta
    ) %>%
    select(categoria, brazo, valor)
}

# Prueba: debería darte lo mismo que el lunes (91 %, 91.8 %, 90.9 %)
fila_tabla(teae, "Any TEAE")

# ---------------------------------------------------------
# PARTE 3. Tabla resumen de AEs por brazo (ENTREGABLE)
# PREDICCIÓN: ¿qué fila crees que tendrá menos pacientes?
# ---------------------------------------------------------
tabla_seguridad <- bind_rows(
  fila_tabla(teae, "Any TEAE"),
  fila_tabla(teae %>% filter(AEREL == "Y"),
             "Treatment-related TEAE"),
  fila_tabla(teae %>% filter(AETOXGR %in% c("3", "4", "5")),
             "Grade >=3 TEAE"),
  fila_tabla(teae %>% filter(AESER == "Y"),
             "Serious TEAE"),
  fila_tabla(teae %>% filter(AEACN == "DRUG WITHDRAWN"),
             "TEAE leading to treatment discontinuation"),
  fila_tabla(teae %>% filter(AEACN %in% c("DOSE REDUCED", "DRUG INTERRUPTED")),
             "TEAE leading to dose reduction or interruption"),
  fila_tabla(teae %>% filter(AETOXGR == "5"),
             "Grade 5 (fatal) TEAE")
) %>%
  pivot_wider(names_from = brazo, values_from = valor)   # brazos en columnas

tabla_seguridad

# Formato de informe y guardado
tabla_seguridad %>%
  gt() %>%
  cols_label(categoria = "Patients with at least one:") %>%
  tab_header(title = "Overview of treatment-emergent adverse events",
             subtitle = "Safety population, by treatment received") %>%
  tab_source_note("n (%) = patients with at least one event / patients in the arm.") %>%
  gtsave("output/tabla_resumen_AEs.html")

# ---------------------------------------------------------
# PARTE 4. ¿Qué AE preocupa más? AEs de grado >= 3 más frecuentes
# PREDICCIÓN: ¿esperas que el AE más frecuente sea el mismo en los 3 brazos?
# ---------------------------------------------------------
teae %>%
  filter(AETOXGR %in% c("3", "4", "5")) %>%
  distinct(USUBJID, ACTARM, AEDECOD) %>%           # paciente-término, sin repetir
  count(ACTARM, AEDECOD, name = "n") %>%
  left_join(n_brazo, by = "ACTARM") %>%
  mutate(pct = round(100 * n / N, 1)) %>%
  select(AEDECOD, ACTARM, pct) %>%
  pivot_wider(names_from = ACTARM, values_from = pct, values_fill = 0) %>%
  arrange(desc(`A: Drug X`))

# ---------------------------------------------------------
# PARTE 5. Listado de AEs de grado >= 3 (ENTREGABLE)
# Una fila por evento, ordenado por brazo, paciente y día de inicio
# ---------------------------------------------------------
listado_g3 <- teae %>%
  filter(AETOXGR %in% c("3", "4", "5")) %>%
  select(ACTARM, USUBJID, AEBODSYS, AEDECOD, AETOXGR,
         AESER, AEREL, AEACN, AEOUT, ASTDY, AENDY) %>%
  arrange(ACTARM, USUBJID, ASTDY)

nrow(listado_g3)
head(listado_g3, 10)

write.csv(listado_g3, "output/listado_AEs_grado3.csv", row.names = FALSE)

View(listado_g3)

# ¿Cuántos pacientes tienen más de un AE fatal?
teae %>%
  filter(AEOUT == "FATAL") %>%
  count(USUBJID) %>%
  filter(n > 1) %>%
  nrow()

# HALLAZGO: 101 pacientes con más de un AE fatal (fechas de fin distintas).
# Un paciente solo puede morir una vez -> query: confirmar qué AE causó
# la muerte y la fecha, y corregir el desenlace del resto. Cruzar con DTHDT.

# ---------------------------------------------------------
# PENDIENTE: 96 eventos con AEACN = "DRUG WITHDRAWN" en 83 pacientes.
# Revisar fechas de inicio: ¿simultáneos (válido) o discontinuación repetida (query)?

# ---------------------------------------------------------
# PARTE 6. Pacientes con más de un AE que llevó a retirar el fármaco
# PREDICCIÓN: ¿cuántos pacientes? ¿empezarán sus AEs el mismo día?
# ---------------------------------------------------------
retiros <- teae %>%
  filter(AEACN == "DRUG WITHDRAWN") %>%
  select(USUBJID, ACTARM, AEDECOD, AETOXGR, ASTDY, AENDY)

# Solo los pacientes que aparecen más de una vez
multiples <- retiros %>%
  group_by(USUBJID) %>%
  filter(n() > 1) %>%
  arrange(USUBJID, ASTDY)

n_distinct(multiples$USUBJID)
print(multiples, n = Inf)

# Por paciente: cuántos AEs con retirada y en cuántos días distintos empezaron
multiples %>%
  summarise(n_aes = n(), dias_distintos = n_distinct(ASTDY))

# HALLAZGO: 12 pacientes con >1 AE con AEACN = "DRUG WITHDRAWN", todos en
# fechas distintas (11 con 2, 1 con 3). Discontinuación permanente repetida:
# query. Además, retiradas por AEs de grado 1 y episodios solapados del
# mismo término (posibles duplicados).
# Siguiente comprobación: cruzar con TRTEDTM de ADSL.
