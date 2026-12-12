# =========================================================
# Semana 5 · Bloque 1 (arrancar): supervivencia (tiempo hasta evento)
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Ejecuta bloque a bloque. PREDICCIÓN antes de los bloques marcados,
# comprobando que tu número cabe en lo que ya sabes.
# Debajo de cada resultado importante, un comentario "# ->".

library(dplyr)
library(tidyr)
library(survival)
library(ggsurvfit)
library(random.cdisc.data)

# Eficacia: población ITT y brazo asignado (ARM)
adsl  <- cadsl  %>% filter(ITTFL == "Y")
adtte <- cadtte %>% filter(ITTFL == "Y")

# ---------------------------------------------------------
# PARTE 1. Estructura de ADTTE
# Una fila por paciente y parámetro (OS, PFS...)
# CNSR: 0 = evento, 1 = censura (convención de ADaM)
# ---------------------------------------------------------
names(adtte)
count(adtte, PARAMCD, PARAM)
count(adtte, PARAMCD, AVALU)      # ¿días o meses?
count(adtte, PARAMCD, CNSR)

# ---------------------------------------------------------
# PARTE 2. Un paciente: tiempos, eventos y censuras
# Es id-128, el que murió por un AE (semana 1)
# PREDICCIÓN: en OS, ¿qué valor de CNSR debería tener?
# ---------------------------------------------------------
paciente <- adsl$USUBJID[1]
paciente

adtte %>%
  filter(USUBJID == paciente) %>%
  select(any_of(c("PARAMCD", "AVAL", "AVALU", "CNSR", "EVNTDESC", "CNSDTDSC")))
# -> id-128: OS = 78 días (evento: muerte), pero en ADSL muere el día 1105. CRSD = OS (imposible).

# ---------------------------------------------------------
# PARTE 3. Comprobaciones de revisión
# ---------------------------------------------------------
os <- adtte %>% filter(PARAMCD == "OS")

# 3a. Muertes en ADSL frente a eventos de OS
# PREDICCIÓN: si los datos son coherentes, ¿qué combinaciones deberían salir?
count(os, DTHFL, CNSR)
# -> 173/400 (43 %) inconsistentes entre DTHFL (ADSL) y CNSR (OS): 144 vivos con evento, 29 muertos censurados.

# 3b. La PFS no puede ser más larga que la OS
# (morir también es un evento de PFS)
# PREDICCIÓN: ¿cuántos pacientes tendrán PFS > OS?
adtte %>%
  filter(PARAMCD %in% c("OS", "PFS")) %>%
  select(USUBJID, PARAMCD, AVAL) %>%
  pivot_wider(names_from = PARAMCD, values_from = AVAL) %>%
  filter(PFS > OS) %>%
  nrow()
# -> 0 pacientes con PFS > OS: coherente.

# ---------------------------------------------------------
# PARTE 4. Kaplan-Meier de supervivencia global (OS) por brazo
# Ojo: Surv() necesita 1 = evento, así que evento = 1 - CNSR
# ---------------------------------------------------------
os <- os %>%
  mutate(meses  = if_else(AVALU == "DAYS", AVAL / 30.4375, AVAL),
         evento = 1 - CNSR)

km_os <- survfit(Surv(meses, evento) ~ ARM, data = os)

km_os                                   # n, eventos y mediana por brazo
summary(km_os, times = c(12, 24))       # supervivencia a 12 y 24 meses

survfit2(Surv(meses, evento) ~ ARM, data = os) %>%
  ggsurvfit() +
  add_censor_mark() +
  add_risktable() +
  labs(title = "Kaplan-Meier: overall survival (ITT)",
       x = "Months since randomisation",
       y = "Overall survival probability")

ggsave("output/km_os.png", width = 9, height = 6)
# -> OS: mediana no alcanzada con Drug X y placebo; 9,4 meses con la combinación. OS a 12 meses: 56,7 / 56,7 / 47,7 %.
# -> Todas las muertes antes de 10 meses, meseta posterior; seguimiento máx. ~16 meses frente a ~36 en ADSL.