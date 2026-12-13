# =========================================================
# Semana 5 · Bloque 2 (construir): log-rank, Cox y HR
# Proyecto: oncology-clinical-data-review
# Datos: random.cdisc.data (estudio sintético de oncología, ADaM)
# =========================================================
# Ejecuta bloque a bloque. PREDICCIÓN antes de los bloques marcados.
# Debajo de cada resultado importante, un comentario "# ->".

library(dplyr)
library(survival)
library(ggsurvfit)
library(random.cdisc.data)

adtte <- cadtte %>%
  filter(ITTFL == "Y") %>%
  mutate(meses  = if_else(AVALU == "DAYS", AVAL / 30.4375, AVAL),
         evento = 1 - CNSR,
         ARM    = relevel(factor(ARM), ref = "B: Placebo"))  # placebo = referencia

os  <- adtte %>% filter(PARAMCD == "OS")
pfs <- adtte %>% filter(PARAMCD == "PFS")

# ---------------------------------------------------------
# PARTE 1. Log-rank: ¿las curvas de OS son distintas?
# Compara las curvas enteras. Da un p-valor, no el tamaño del efecto.
# PREDICCIÓN: con lo que viste en la curva, ¿p < 0,05 o no?
# ---------------------------------------------------------
survdiff(Surv(meses, evento) ~ ARM, data = os)          # los tres brazos

# Cada brazo activo frente a placebo
survdiff(Surv(meses, evento) ~ ARM,
         data = os %>% filter(ARM %in% c("B: Placebo", "A: Drug X")))
survdiff(Surv(meses, evento) ~ ARM,
         data = os %>% filter(ARM %in% c("B: Placebo", "C: Combination")))
# -> Log-rank OS: global p = 0.2; Drug X vs placebo p = 1; combinación vs placebo p = 0.1

all.equal(sort(os$meses[os$ARM == "A: Drug X"]),
          sort(os$meses[os$ARM == "B: Placebo"]))
# -> Tiempos de OS de Drug X y placebo muy parecidos pero no idénticos (diferencia media 2,9 %)

# ---------------------------------------------------------
# PARTE 2. Modelo de Cox: hazard ratio (HR) frente a placebo
# HR < 1: menos riesgo de muerte que con placebo (favorece al tratamiento)
# HR > 1: más riesgo
# PREDICCIÓN: ¿HR de la combinación mayor o menor que 1? ¿El IC incluirá el 1?
# ---------------------------------------------------------
cox_os <- coxph(Surv(meses, evento) ~ ARM, data = os)
summary(cox_os)      # mira exp(coef) = HR, y lower .95 / upper .95

# ---------------------------------------------------------
# PARTE 3. Cox estratificado por los factores de aleatorización
# Compara los brazos DENTRO de cada estrato (como se aleatorizó)
# PREDICCIÓN: ¿el HR cambiará mucho respecto a la parte 2?
# ---------------------------------------------------------
cox_os_estrat <- coxph(Surv(meses, evento) ~ ARM + strata(STRATA1, STRATA2),
                       data = os)
summary(cox_os_estrat)
# -> Cox estratificado: Drug X HR 0.99 (0.69-1.43); combinación HR 1.30 (0.92-1.85). Consistente con el no estratificado.

# ---------------------------------------------------------
# PARTE 4. PFS: Kaplan-Meier y Cox
# PREDICCIÓN: ¿mediana de PFS más corta o más larga que la de OS?
# ---------------------------------------------------------
km_pfs <- survfit(Surv(meses, evento) ~ ARM, data = pfs)
km_pfs

survfit2(Surv(meses, evento) ~ ARM, data = pfs) %>%
  ggsurvfit() +
  add_censor_mark() +
  add_risktable() +
  labs(title = "Kaplan-Meier: progression-free survival (ITT)",
       x = "Months since randomisation",
       y = "Progression-free survival probability")

ggsave("output/km_pfs.png", width = 9, height = 6)

cox_pfs <- coxph(Surv(meses, evento) ~ ARM + strata(STRATA1, STRATA2), data = pfs)
summary(cox_pfs)
# -> PFS mediana: 8.4 / 8.6 / 7.6 meses. HR estratif. vs placebo: Drug X 0.89 (0.65-1.22); combinación 1.26 (0.93-1.70)