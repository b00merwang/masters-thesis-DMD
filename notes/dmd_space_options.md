# Ways to put DMD inside the model ("working in DMD space")

Context: Code 77 showed the NN alone beats NN + refit for the field (d = 5:
0.441 vs 0.463 at 20 steps, run 3); Code 78 showed feeding the DMD-advanced
state back to the NN is much worse (0.65). DMD after the NN or driving the
NN's inputs does not help. Options that put DMD inside the model:

1. **Learn the innovation** (Code 79). x̂_{k+1} = Ã_k x̂_k + NN(states):
   DMD gives the linear prediction, the NN learns e = x_{k+1} − Ã_k x_k, the
   innovation term of the update identity. Multi-step: feedback DMD with a
   learned innovation.
2. **Fixed DMD coordinates.** One piDMD operator fitted on all training
   data; its eigenvectors replace POD as state coordinates (fixed
   frequencies and growth rates). Mainly a change of basis; gain is
   interpretability.
3. **Train through the refit.** The piDMD fit is differentiable least
   squares: train the NN so the refit operator matches the measured future
   operator (loss in operator space; optimizes Ã accuracy directly).
   Rollout-style training failed before (Code 65).
4. **Learned linear coordinates (Koopman autoencoder, Lusch et al. 2018).**
   Encoder to a latent space where DMD acts linearly, decoder back. A new
   project; beyond the thesis timeline.

Also open: score operator accuracy of the refit Ã_k against measured
future operators (operator and spectral error), the right metric if Ã is
the forecast object.
