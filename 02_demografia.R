# =========================================================
# Seman
a 1 · Bloque 2 (construir): demografía y diseño del estudio
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Cómo usarlo: ejecuta bloque a bloque con Ctrl + Enter.
# Antes de cada bloque marcado con "PREDICCIÓN", escribe qué esperas.

library(dplyr)
library(gtsummary)
library(gt)
library(random.cdisc.data)

adsl <- cadsl

# ---------------------------------------------------------
# PARTE 1. Poblaciones de análisis
# PREDICCIÓN: ¿cuántos pacientes tendrán ITTFL = "Y"? ¿y SAFFL = "Y"?
# ---------------------------------------------------------
count(adsl, ITTFL)
count(adsl, SAFFL)

# ---------------------------------------------------------
# PARTE 2. Datos para describir el diseño del estudio
# (lo usarás para escribir tu párrafo)
# ---------------------------------------------------------

# ¿Cuántos países y cuántos centros?
n_distinct(adsl$COUNTRY)
n_distinct(adsl$SITEID)
count(adsl, COUNTRY, sort = TRUE)

# ¿Cuándo se aleatorizó? (primera y última fecha)
range(adsl$RANDDT)

# Factores de estratificación
count(adsl, STRATA1)
count(adsl, STRATA2)

# Equilibrio de brazos entre estratos
count(adsl, STRATA1, ARM)
count(adsl, STRATA2, ARM)

# ¿Cuántos completaron el estudio y por qué discontinuaron los demás?
# PREDICCIÓN: ¿qué motivo de discontinuación será el más frecuente?
count(adsl, EOSSTT)
count(adsl, DCSREAS, sort = TRUE)

# ---------------------------------------------------------
# PARTE 3. Tabla de demografía por brazo (ENTREGABLE)
# Población: ITT (todos los aleatorizados)
# ---------------------------------------------------------
tabla_demo <- adsl %>%
  filter(ITTFL == "Y") %>%
  select(ARM, AGE, SEX, RACE) %>%
  tbl_summary(
    by = ARM,                                   # una columna por brazo
    type = all_continuous() ~ "continuous2",    # varias filas para la edad
    statistic = all_continuous() ~ c("{mean} ({sd})",
                                     "{median} ({min}, {max})"),
    label = list(AGE ~ "Age (years)",
                 SEX ~ "Sex",
                 RACE ~ "Race"),
    digits = all_continuous() ~ 1
  ) %>%
  add_overall() %>%                             # columna con el total
  modify_header(label ~ "**Characteristic**") %>%
  bold_labels()

tabla_demo   # se ve en el panel Viewer (abajo a la derecha)

# Guardar la tabla en una carpeta "output" del proyecto
dir.create("output", showWarnings = FALSE)
tabla_demo %>%
  as_gt() %>%
  gtsave("output/tabla_demografia.html")
