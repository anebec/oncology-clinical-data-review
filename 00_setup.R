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
