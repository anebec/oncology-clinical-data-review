# =========================================================
# Semana 4 · Bloque 1 (arrancar): eficacia en oncología (RECIST)
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Ejecuta bloque a bloque. PREDICCIÓN antes de los bloques marcados,
# y comprueba que tu número cabe en lo que ya sabes.
# Debajo de cada resultado importante, un comentario "# ->".

library(dplyr)
library(tidyr)
library(random.cdisc.data)

# Eficacia: población ITT y brazo ASIGNADO (ARM)
adsl <- cadsl %>% filter(ITTFL == "Y")
n_brazo <- adsl %>% count(ARM, name = "N")

adrs <- cadrs   # respuesta tumoral (una fila por paciente, parámetro y visita)
adtr <- cadtr   # mediciones de lesiones (suma de diámetros)

# ---------------------------------------------------------
# PARTE 1. Estructura de ADRS (respuesta)
# ---------------------------------------------------------
names(adrs)
count(adrs, PARAMCD, PARAM)
count(adrs, AVALC)
count(adrs, AVISIT)

count(adrs, PARAMCD, AVISIT)
adrs %>% filter(AVISIT %in% c("SCREENING", "BASELINE")) %>% count(PARAMCD, AVISIT, AVALC)
# HALLAZGO: OVRINV tiene respuesta SD en SCREENING y BASELINE (800 registros).
# Sin sentido: la respuesta se mide respecto a la basal -> error de derivación.
# Consecuencia: 9 pacientes con BOR = SD "alcanzada en screening".
# Revisar con DM/programación: excluir visitas pre-tratamiento de la BOR.

# ---------------------------------------------------------
# PARTE 2. Estructura de ADTR (lesiones)
# ---------------------------------------------------------
names(adtr)
count(adtr, PARAMCD, PARAM)
count(adtr, AVISIT)

#En ADSL había una variable BMEASIFL: si el paciente tenía enfermedad medible en la basal, vimos que había pacientes que no tenían.  
adtr %>%
  filter(AVISIT == "BASELINE") %>%
  count(BMEASIFL, sin_valor = is.na(AVAL))

adtr %>%
  filter(BMEASIFL == "Y") %>%
  filter(USUBJID == first(USUBJID)) %>%
  select(USUBJID, AVISIT, DTYPE, ABLFL, AVAL, BASE, PCHG)

adrs %>%
  filter(USUBJID == "AB12345-BRA-1-id-105") %>%
  select(PARAMCD, AVISIT, AVALC)

# HALLAZGO (paciente id-105): ADRS no cuadra con ADTR en ninguna visita.
# C2: -13 % (SD) pero PR; C4: +34 % vs nadir (PD) pero SD;
# EOI: CR con suma de 141.6 mm (imposible); BOR = CR en C2, donde la visita es PR.
# Además: BASE (167.4) no es trazable y el nadir derivado incluye valores post-PD.

# ---------------------------------------------------------
# PARTE 3. Mejor respuesta global (BOR) y tasa de respuesta objetiva (ORR)
# Cambia el código si en la parte 1 el parámetro se llama distinto
# PREDICCIÓN: ¿qué ORR esperas por brazo? ¿Entre cuánto divides?
# ---------------------------------------------------------
param_best <- "BESRSPI"

best <- adrs %>%
  filter(PARAMCD == param_best) %>%
  select(USUBJID, ARM, AVALC)

nrow(best)
n_distinct(best$USUBJID)
count(best, ARM, AVALC)

# ORR = pacientes con CR o PR / pacientes ITT del brazo
orr <- best %>%
  filter(AVALC %in% c("CR", "PR")) %>%
  distinct(USUBJID, ARM) %>%
  count(ARM, name = "n") %>%
  left_join(n_brazo, by = "ARM") %>%
  mutate(pct = round(100 * n / N, 1))

orr

# ---------------------------------------------------------
# PARTE 4. Un paciente: lesiones y respuesta visita a visita
# Cambia el código de la suma de diámetros si se llama distinto
# ---------------------------------------------------------
param_sld <- "SLDINV"

paciente <- best$USUBJID[1]
paciente

adtr %>%
  filter(USUBJID == paciente, PARAMCD == param_sld) %>%
  select(USUBJID, AVISIT, AVAL, BASE, PCHG)

adrs %>%
  filter(USUBJID == paciente) %>%
  select(USUBJID, PARAMCD, AVISIT, AVALC)

# ---------------------------------------------------------
# PARTE 5. Comprobación: ¿la respuesta cuadra con las mediciones?
# RECIST 1.1 (lesiones diana):
#   PR: descenso >= 30 % de la suma respecto a la basal
#   PD: aumento >= 20 % respecto al nadir (y >= 5 mm absolutos)
# Simplificación: comparamos con el mejor cambio respecto a la basal
# PREDICCIÓN: ¿cuántos pacientes con PR/CR tendrán un descenso < 30 %?
# ---------------------------------------------------------
mejor_cambio <- adtr %>%
  filter(PARAMCD == param_sld, !AVISIT %in% c("SCREENING", "BASELINE")) %>%
  group_by(USUBJID) %>%
  summarise(mejor_pchg = min(PCHG, na.rm = TRUE), .groups = "drop")

revision_respuesta <- best %>%
  left_join(mejor_cambio, by = "USUBJID") %>%
  mutate(segun_medidas = case_when(
    is.na(mejor_pchg)  ~ "Sin mediciones",
    mejor_pchg <= -30  ~ "Descenso >= 30 %",
    TRUE               ~ "Descenso < 30 % o aumento"
  ))

count(revision_respuesta, AVALC, segun_medidas)
# -> 275/391 pacientes con BOR CR/PR sin descenso >= 30 % (70 %).
# CR requiere -100 %: revisar también las 99 CR con descenso >= 30 %.
# 5 SD con descenso >= 30 %: posible PR no confirmada, revisar antes de query.
# Pacientes sin enfermedad medible (BMEASIFL = N) tienen sumas post-basales.