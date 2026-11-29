# =============================================================================
# funciones.R · Funciones compartidas del proyecto
# =============================================================================

# Nombres de columna simples (sin espacios, tildes ni símbolos)
limpiar_nombres <- function(x) {
  x |>
    stringr::str_replace_all("η", "eta") |>
    stringr::str_replace_all("μ", "mu") |>
    stringr::str_replace_all("Δ", "delta") |>
    stringr::str_replace_all("ρ", "rho") |>
    iconv(to = "ASCII//TRANSLIT") |>
    stringr::str_to_lower() |>
    stringr::str_replace_all("[^a-z0-9]+", "_") |>
    stringr::str_replace_all("^_|_$", "")
}

# Factor beta1 del bloque rectangular equivalente (ACI 318-19, 22.2.2.4.3;
# la Norma E.060, art. 10.2.7.3, usa el mismo valor)
beta1 <- function(fc) pmin(0.85, pmax(0.65, 0.85 - 0.05 * (fc - 28) / 7))

# Momento nominal por compatibilidad de deformaciones (ACI 318-19 / E.060):
# bloque rectangular equivalente, deformación última del concreto 0,003,
# acero elastoplástico perfecto (Es = 200 000 MPa) y acero en compresión.
# Unidades: mm, mm², MPa. Resultado en kN·m.
mn_compatibilidad <- function(b, d, dp, As, Asp, fy, fyp, fc,
                              Es = 200000, ecu = 0.003) {
  if (any(is.na(c(b, d, As, fy, fc)))) return(NA_real_)
  if (is.na(Asp) || Asp == 0 || is.na(dp)) { Asp <- 0; dp <- 0.1 * d }
  if (is.na(fyp)) fyp <- fy
  b1 <- beta1(fc)
  equilibrio <- function(c) {
    fs  <- pmin(fy, pmax(-fy, Es * ecu * (d - c) / c))
    fsp <- pmax(-fyp, pmin(fyp, Es * ecu * (c - dp) / c))
    Cc  <- 0.85 * fc * b * b1 * c
    Cs  <- Asp * (fsp - ifelse(b1 * c > dp, 0.85 * fc, 0))
    Cc + Cs - As * fs
  }
  c <- uniroot(equilibrio, c(1e-3, 1.5 * d))$root
  fsp <- pmax(-fyp, pmin(fyp, Es * ecu * (c - dp) / c))
  a   <- b1 * c
  Cc  <- 0.85 * fc * b * a
  Cs  <- Asp * (fsp - ifelse(a > dp, 0.85 * fc, 0))
  (Cc * (d - a / 2) + Cs * (d - dp)) / 1e6
}

# Eta cuadrado: proporción de la varianza de y explicada por los grupos g
eta2 <- function(y, g) {
  ok <- !is.na(y) & !is.na(g)
  y <- y[ok]; g <- g[ok]
  sum((ave(y, g) - mean(y))^2) / sum((y - mean(y))^2)
}
