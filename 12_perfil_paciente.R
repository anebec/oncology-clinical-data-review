# =========================================================
# Semana 6 · Bloque 1 (arrancar): perfil de un paciente
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Idea: juntar en una sola vista todo lo de un paciente
# (ADSL + ADAE + ADLB + ADTR/ADRS + ADTTE).
# Cambiando "paciente" se genera el perfil de cualquier otro.
# El miércoles esto se convierte en un informe de Quarto.

library(dplyr)
library(ggplot2)
library(random.cdisc.data)

# Cargar las tablas
adsl  <- cadsl
adae  <- cadae
adlb  <- cadlb
adrs  <- cadrs
adtr  <- cadtr
adtte <- cadtte

# ---------------------------------------------------------
# PARTE 0. Elegir paciente de referencia (limpio)
# ---------------------------------------------------------
# 1. Pacientes vivos en ADSL y censurados en OS
vivos_censurados <- adtte %>%
  filter(PARAMCD == "OS", DTHFL == "N", CNSR == 1) %>%
  pull(USUBJID)

# 2. Pacientes con algún AE de grado 4 o 5
con_grado_alto <- adae %>%
  filter(AETOXGR %in% c("4", "5")) %>%
  pull(USUBJID)

# 3. Pacientes con al menos un AE
con_AE <- adae$USUBJID

# 4. Candidatos: del grupo 1, sin AE de grado alto y con enfermedad medible
candidatos <- adsl %>%
  filter(USUBJID %in% vivos_censurados,
         !USUBJID %in% con_grado_alto,
         USUBJID %in% con_AE,
         BMEASIFL == "Y") %>%
  select(USUBJID, ARM)

nrow(candidatos)
head(candidatos)

# 3. El paciente del perfil (lo cambias después de ver los candidatos)
paciente <- "AB12345-USA-17-id-142"

# ---------------------------------------------------------
# PARTE 1. Ficha del paciente (ADSL)
# ---------------------------------------------------------
ficha <- adsl %>%
  filter(USUBJID == paciente) %>%
  select(USUBJID, ARM, ACTARM, AGE, SEX, RACE, COUNTRY,
         RANDDT, TRTSDTM, TRTEDTM, EOSSTT, DCSREAS,
         DTHFL, DTHDT, DTHCAUS, DTHADY)

glimpse(ficha)
#Hemos elegido el paciente id-142 que recibe tratamiento durante 3 años, no tiene AEs graves pero tiene algún AE, tiene enfermedad medible y está vivo en ADSL y censurado en OS. 
# ---------------------------------------------------------
# PARTE 2. Eventos adversos: tabla y cronología
# Cada barra va del día de inicio al día de fin del AE
# ---------------------------------------------------------
aes_p <- adae %>%
  filter(USUBJID == paciente) %>%
  arrange(ASTDY) %>%
  mutate(etiqueta = paste0(AEDECOD, " (", row_number(), ")"),
         fin      = coalesce(AENDY, ASTDY)) %>%       # AE sin fecha de fin
  select(etiqueta, AETOXGR, AESER, AEREL, AEACN, AEOUT, ASTDY, AENDY, fin)

aes_p
#Tiene 2 AEs de grado 1 y 2. Inconsistencias que necesitan query: están marcados como seríos (podría ser correcto) pero estaría  bien confirmarlo; tienen fecha de fin pero están marcados como recovering/resolving.

ggplot(aes_p, aes(y = reorder(etiqueta, -ASTDY))) +
  geom_segment(aes(x = ASTDY, xend = fin,
                   yend = reorder(etiqueta, -ASTDY), colour = AETOXGR),
               linewidth = 4) +
  labs(title = paste("Adverse events –", paciente),
       x = "Study day", y = NULL, colour = "CTCAE grade") +
  theme_minimal()

# ---------------------------------------------------------
# PARTE 3. Laboratorio a lo largo del tiempo
# Líneas discontinuas: límites del rango normal
# ---------------------------------------------------------
lab_p <- adlb %>%
  filter(USUBJID == paciente) %>%
  select(PARAMCD, AVISIT, ADY, AVAL, ANRLO, ANRHI, ANRIND)

ggplot(lab_p, aes(x = ADY, y = AVAL)) +
  geom_line() +
  geom_point(aes(colour = ANRIND), size = 2) +
  geom_hline(aes(yintercept = ANRHI), linetype = "dashed") +
  geom_hline(aes(yintercept = ANRLO), linetype = "dashed") +
  facet_wrap(~ PARAMCD, scales = "free_y") +
  labs(title = paste("Laboratory –", paciente),
       x = "Study day", y = "Value", colour = "Range") +
  theme_minimal()
#Inconsistencia de cronología: el laboratorio de semanas 1-5 aparece entre los días 230 y 1020.

# ---------------------------------------------------------
# PARTE 4. Tumor: suma de diámetros y respuesta en cada visita
# ---------------------------------------------------------
tumor_p <- adtr %>%
  filter(USUBJID == paciente, PARAMCD == "SLDINV", !(DTYPE %in% "MINIMUM")) %>%
  select(AVISIT, ADY, AVAL, PCHG)

resp_p <- adrs %>%
  filter(USUBJID == paciente, PARAMCD == "OVRINV") %>%
  select(AVISIT, respuesta = AVALC)

tumor_resp <- tumor_p %>%
  left_join(resp_p, by = "AVISIT")

tumor_resp
# Varias inconsistencias: respuesta SD en baseline y screening, basal sin suma de diámetros y referencia del cambio desconocida; follow up (dia 421) antes de End of induction (dia 627) y cycle 2 (la cronología de visitas no tiene sentido), CR con 162mm de suma, PD en el valor más bajo de todos, PFS censurada en día 210 con evaluaciones tumorales hasta el día 718. No sabemos de donde saca el dato de basal y OS está censurada en día 452 cuando tiene AEs el día 1081. 
ggplot(tumor_resp, aes(x = ADY, y = AVAL)) +
  geom_line() +
  geom_point(size = 2) +
  geom_text(aes(label = respuesta), vjust = -1) +
  labs(title = paste("Sum of target lesion diameters –", paciente),
       x = "Study day", y = "Sum of diameters (mm)") +
  theme_minimal()

# ---------------------------------------------------------
# PARTE 5. Supervivencia (OS y PFS)
# ---------------------------------------------------------
adtte %>%
  filter(USUBJID == paciente, PARAMCD %in% c("OS", "PFS")) %>%
  select(PARAMCD, AVAL, AVALU, CNSR, EVNTDESC)

