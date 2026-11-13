# Semana 0: comprobar que los datos cargan

library(dplyr)
library(pharmaversesdtm)
library(pharmaverseadam)

# Tabla de demografía (SDTM DM)
dm <- pharmaversesdtm::dm

# Número de pacientes únicos
n_distinct(dm$USUBJID)

# Pacientes por brazo
count(dm, ARM)

# Qué conjuntos de datos ADaM hay (buscamos los de oncología)
data(package = "pharmaverseadam")$results[, "Item"]

# Comprobación de datos de oncología

# 1. ¿Los pacientes de oncología son los del estudio piloto?
head(unique(pharmaverseadam::adrs_onco$USUBJID))
head(unique(pharmaverseadam::adsl$USUBJID))

# 2. ¿Los AEs de pharmaverse tienen grado CTCAE?
grep("TOX|SEV", names(pharmaverseadam::adae), value = TRUE)

# 3. Alternativa: random.cdisc.data
library(random.cdisc.data)
count(cadsl, ARM)
grep("TOX", names(cadae), value = TRUE)

