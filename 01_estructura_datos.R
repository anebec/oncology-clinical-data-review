# =========================================================
# Semana 1 · Bloque 1 (arrancar): estructura de los datos
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Cómo usarlo: ejecuta línea a línea con Ctrl + Enter,
# mira qué sale en la consola y entiende cada paso antes de seguir.

library(dplyr)
library(random.cdisc.data)

# ---------------------------------------------------------
# 1. ADSL: la tabla de pacientes (una fila por paciente)
# ---------------------------------------------------------
adsl <- cadsl

# Filas y columnas
dim(adsl)

# Nombres de todas las variables
names(adsl)

# Vistazo: cada variable, su tipo y los primeros valores
glimpse(adsl)

# ¿Una fila por paciente? Si los dos números coinciden, sí.
nrow(adsl)
n_distinct(adsl$USUBJID)

# ---------------------------------------------------------
# 2. Los verbos básicos de dplyr
#    %>% se lee "y después": coge esto y pásaselo a lo siguiente
# ---------------------------------------------------------

# select(): quedarte con algunas COLUMNAS
adsl_corta <- adsl %>%
  select(USUBJID, ARM, AGE, SEX, COUNTRY)
head(adsl_corta)

# filter(): quedarte con algunas FILAS
mujeres <- adsl %>%
  filter(SEX == "F")
nrow(mujeres)

# mutate(): crear una variable NUEVA
adsl_corta <- adsl_corta %>%
  mutate(GRUPO_EDAD = if_else(AGE >= 65, ">=65", "<65"))
count(adsl_corta, GRUPO_EDAD)

# group_by() + summarise(): RESUMIR por grupos
adsl %>%
  group_by(ARM) %>%
  summarise(
    n          = n(),
    edad_media = mean(AGE),
    edad_min   = min(AGE),
    edad_max   = max(AGE)
  )

# count(): atajo para contar por categorías
count(adsl, ARM, SEX)

# ---------------------------------------------------------
# 3. Otras tablas y la clave que las une: USUBJID
# ---------------------------------------------------------
adae <- cadae   # eventos adversos: una fila por AE
adlb <- cadlb   # laboratorio: una fila por paciente, parámetro y visita

dim(adae)
dim(adlb)

# Un paciente aparece UNA vez en ADSL y VARIAS veces en ADAE
paciente <- adsl$USUBJID[1]
paciente

adae %>%
  filter(USUBJID == paciente) %>%
  select(USUBJID, AEDECOD, AETOXGR)

# left_join(): UNIR tablas por USUBJID
# Cogemos 3 columnas de ADAE y les añadimos edad y sexo desde ADSL
ae_con_edad <- adae %>%
  select(USUBJID, AEDECOD, AETOXGR) %>%
  left_join(adsl %>% select(USUBJID, AGE, SEX), by = "USUBJID")

head(ae_con_edad)
nrow(ae_con_edad)
