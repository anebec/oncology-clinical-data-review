# =========================================================
# Semana 2 · Bloque 1 (arrancar): revisión de seguridad (AEs)
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Cómo usarlo: ejecuta bloque a bloque con Ctrl + Enter.
# Antes de cada bloque marcado con "PREDICCIÓN", escribe qué esperas.

library(dplyr)
library(random.cdisc.data)

# Población de seguridad (todos los que recibieron al menos una dosis)
adsl <- cadsl %>%
  filter(SAFFL == "Y")

adae <- cadae

# ---------------------------------------------------------
# PARTE 1. Las variables clave de ADAE
# ---------------------------------------------------------
names(adae)

# ¿El AE empezó o empeoró después de la primera dosis? (TEAE)
count(adae, TRTEMFL)

# Grado CTCAE
count(adae, AETOXGR)

# ¿Serio? (SAE)
count(adae, AESER)

# ¿Relacionado con el fármaco, según el investigador?
count(adae, AEREL)

# Desenlace del AE
count(adae, AEOUT)

# Qué se hizo con el fármaco por el AE
count(adae, AEACN)

# ¿Los pacientes con un AE de grado 5 constan como muertos en ADSL?
adae %>%
  filter(AETOXGR == "5") %>%
  distinct(USUBJID, DTHFL) %>%
  count(DTHFL)

# HALLAZGO: 221 pacientes con >=1 AE de grado 5; 183 constan vivos (DTHFL = N).
# Inconsistencia masiva -> sospecha de error sistemático, escalar a DM y PV.

# ---------------------------------------------------------
# PARTE 2. Eventos frente a pacientes
# PREDICCIÓN: ¿cuántos pacientes distintos tienen al menos un AE?
# ¿y cuántos no tienen ninguno?
# ---------------------------------------------------------
nrow(adae)                    # número de EVENTOS
n_distinct(adae$USUBJID)      # número de PACIENTES con algún AE

# Pacientes de la población de seguridad sin ningún AE
adsl %>%
  filter(!USUBJID %in% adae$USUBJID) %>%
  nrow()

# ¿Algún paciente recibió un brazo distinto del asignado?
sum(adsl$ARM != adsl$ACTARM)

# Denominador: pacientes por brazo RECIBIDO (seguridad -> ACTARM)
n_brazo <- adsl %>%
  count(ACTARM, name = "N")
n_brazo

# Solo los TEAEs, que son los que entran en las tablas de seguridad
teae <- adae %>%
  filter(TRTEMFL == "Y")

# PREDICCIÓN: ¿qué % de pacientes tendrá al menos un TEAE en cada brazo?
# Pacientes con >= 1 TEAE, por brazo
teae %>%
  distinct(USUBJID, ACTARM) %>%          # una fila por paciente
  count(ACTARM, name = "n") %>%
  left_join(n_brazo, by = "ACTARM") %>%
  mutate(pct = round(100 * n / N, 1))

# Pacientes con >= 1 TEAE de grado 3 o más, por brazo
teae %>%
  filter(AETOXGR %in% c("3", "4", "5")) %>%
  distinct(USUBJID, ACTARM) %>%
  count(ACTARM, name = "n") %>%
  left_join(n_brazo, by = "ACTARM") %>%
  mutate(pct = round(100 * n / N, 1))

# Pacientes con >= 1 TEAE serio, por brazo
teae %>%
  filter(AESER == "Y") %>%
  distinct(USUBJID, ACTARM) %>%
  count(ACTARM, name = "n") %>%
  left_join(n_brazo, by = "ACTARM") %>%
  mutate(pct = round(100 * n / N, 1))

# ---------------------------------------------------------
# PARTE 3. Comprobación sistemática: muerte por AE sin AE de grado 5
# (el hallazgo de la semana 1, ahora en los 400 pacientes)
# PREDICCIÓN: ¿cuántos pacientes murieron por un AE? ¿en cuántos
# falta un AE de grado 5?
# ---------------------------------------------------------
muertes_ae <- adsl %>%
  filter(DTHCAUS == "ADVERSE EVENT") %>%
  select(USUBJID, ACTARM, DTHDT)

nrow(muertes_ae)

# Grado máximo y si hay algún AE con desenlace fatal, por paciente
# (AETOXGR es un factor: hay que pasarlo a texto y luego a número)
resumen_ae <- adae %>%
  group_by(USUBJID) %>%
  summarise(
    grado_max    = max(as.numeric(as.character(AETOXGR))),
    alguno_fatal = any(AEOUT == "FATAL")
  )

revision_muertes <- muertes_ae %>%
  left_join(resumen_ae, by = "USUBJID")

revision_muertes

print(revision_muertes, n = 30)

# ¿Cuántos son inconsistentes? (sin grado 5 o sin ningún AE registrado)
revision_muertes %>%
  mutate(inconsistente = is.na(grado_max) | grado_max < 5) %>%
  count(inconsistente)

# ---------------------------------------------------------
# HALLAZGOS SEMANA 2 · BLOQUE 1 (16 nov 2026)
# ---------------------------------------------------------
# 1. AEs fatales en pacientes vivos: 221 pacientes con >=1 AE de grado 5;
#    183 constan vivos (DTHFL = N). Sospecha de error sistemático:
#    escalar a Data Management y Farmacovigilancia.
# 2. Muertes por AE sin AE de grado 5: 15 de 26 pacientes con
#    DTHCAUS = "ADVERSE EVENT".
#    - 2 sin ningún AE registrado (id-217, id-380): falta el AE fatal.
#    - 1 con grado máximo 1 (id-386).
#    - 12 con grado máximo 2-4.
#    Al menos 12 pacientes muertos con AE de grado 5 tienen otra causa
#    de muerte (38 muertos con grado 5 frente a 26 muertes por AE).
# 3. AEACN: 166 AEs con "DOSE INCREASED" (sin sentido clínico como
#    acción por un AE) y 452 "NOT EVALUABLE" (23 %), que son muchísimos.
# 4. Todos los AEs son TEAEs (TRTEMFL = Y): no hay AEs previos a la
#    primera dosis. Poco realista en un estudio de oncología real. 
# 5. Pacientes con >=1 TEAE: ~91 %; grado >=3: 78-83 %; serios: 75-78 %,
#    sin diferencias relevantes entre brazos.