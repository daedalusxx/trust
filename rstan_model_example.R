library(rstan)

set.seed(123)

N <- 100
alpha_true <- 1.5
beta_true <- -0.7
sigma_true <- 0.5
x <- rnorm(N, 0, 1)
y <- alpha_true + beta_true * x + rnorm(N, 0, sigma_true)

stan_data <- list(
  N = N,
  x = x,
  y = y
)

stan_code <- "
data {
  int<lower=0> N;
  vector[N] x;
  vector[N] y;
}
parameters {
  real alpha;
  real beta;
  real<lower=0> sigma;
}
model {
  alpha ~ normal(0, 5);
  beta ~ normal(0, 5);
  sigma ~ exponential(1);
  y ~ normal(alpha + beta * x, sigma);
}
generated quantities {
  vector[N] y_rep;
  for (n in 1:N) {
    y_rep[n] = normal_rng(alpha + beta * x[n], sigma);
  }
}
"

fit <- stan(
  model_code = stan_code,
  data = stan_data,
  iter = 2000,
  warmup = 1000,
  chains = 4,
  seed = 123,
  refresh = 0
)

print(fit, pars = c("alpha", "beta", "sigma"))

posterior <- extract(fit)
summary(
  data.frame(
    alpha = posterior$alpha,
    beta = posterior$beta,
    sigma = posterior$sigma
  )
)
