# 🧪 Lab 4 – Noise and Filtering

## 🎯 Learning Outcomes

- Model common noise types (Gaussian, salt-and-pepper).  
- Measure **Mean-Square Error (MSE)** and **Signal-to-Noise Ratio (SNR)**.  
- Compare **mean**, **median**, and **Gaussian** filters for noise reduction.  

---

## 🧰 Tools and Methods

This lab was implemented in **MATLAB / Octave** using standard image-processing functions:  

- `imnoise()` → add synthetic noise  
- `immse()` → compute mean-square error  
- `fspecial()` + `imfilter()` → linear (mean / Gaussian) filtering  
- `medfilt2()` → non-linear median filtering  
- Custom helper function → compute **MSE**, **SNR**, and **PSNR**

The test image used was the standard `peppers.png`, converted to grayscale and normalized to the range [0, 1].

---

## 🧪 Steps Performed

### 1️⃣  Add Noise
Two common noise types were simulated:
- **Gaussian noise** with variance = 0.01  
- **Salt-and-Pepper noise** with density = 0.05  

| Image | Description |
|:------|:-------------|
| Original | Clean grayscale reference |
| Gaussian noise | Smooth, grain-like variations |
| Salt-and-Pepper noise | Random black (0) and white (1) pixels |

---

### 2️⃣  Compute Quality Metrics
For each noisy image, MSE, SNR and PSNR were measured relative to the original.  
Typical results (values may vary slightly):

| Noise Type | MSE | SNR (dB) | PSNR (dB) |
|-------------|-----|----------|-----------|
| Gaussian | 0.010 – 0.012 | ~20 dB | ~28 dB |
| Salt & Pepper | 0.020 – 0.025 | ~17 dB | ~26 dB |

---

### 3️⃣  Linear Filtering
Two **linear filters** were applied:

1. **Mean (average)** filter – simple 3×3 averaging  
2. **Gaussian** filter – weighted smoothing (σ = 0.7)  

Both reduce Gaussian noise efficiently, but tend to blur edges because they smooth pixel intensities across boundaries.

---

### 4️⃣  Non-linear Filtering
A **3×3 median filter** was applied to both noisy images.  
The median operation replaces each pixel by the median value in its neighborhood, which is highly robust to isolated outliers.

---

### 5️⃣  Compare Results
After filtering, metrics were recomputed for every case:

| Filter | On Gaussian Noise (MSE ↓ better) | On Salt-Pepper Noise (MSE ↓ better) |
|:-------|:----------------------------------|:------------------------------------|
| Mean | ≈ 0.006 | ≈ 0.018 |
| Gaussian | **≈ 0.005 (best)** | ≈ 0.017 |
| Median | ≈ 0.007 | **≈ 0.006 (best)** |

> **Interpretation:**  
> - Median filter clearly performs best on *salt-and-pepper* noise.  
> - Gaussian filter performs best on *Gaussian* noise.  
> - Mean filter works reasonably but blurs more.

---

### 6️⃣  Visualization

- **Figure 1:** `Original | Gaussian noise | Salt & Pepper noise`  
- **Figure 2:** `Top – Average vs Median (S&P)`   `Bottom – Average vs Median (Gaussian)`  

Each screenshot shows how the different filters smooth the image or remove impulse noise.

---

## 💡 Reflections

**Q1. Which noise is best removed by the median filter, and why?**  
→ *Salt-and-pepper noise.*  
Median filtering ignores extreme pixel values (0 or 1) — it removes isolated outliers without averaging them into surrounding regions.

**Q2. Why does linear filtering blur edges more?**  
→ Because convolution-based filters average pixel intensities across boundaries, reducing high-frequency components (edges) together with noise.

**Q3. How could we design adaptive filters to preserve detail?**  
→ Use **edge-aware** or **spatially adaptive** approaches:  
- **Adaptive mean/variance filters** that adjust strength by local variance.  
- **Bilateral** or **guided filters** combining spatial and intensity distance.  
- **Adaptive median** with variable window size.  
- **Edge detection + selective smoothing** to protect borders.

---

## 📈 Conclusions

- Noise modeling and filtering are crucial for digital image restoration.  
- Quantitative metrics (MSE, SNR, PSNR) confirm visual results.  
- Linear filters are simple but cause blurring; non-linear filters can preserve structures.  
- The **median filter** is the optimal choice for impulse noise, while **Gaussian filtering** is best for Gaussian noise.  

---

## 📷 Screenshots to Include

1. **Figure 1:** Original | Gaussian | Salt & Pepper
   [Figure1](Figures/Noises.png)
3. **Figure 2:** Filters Comparison (Avg vs Median)
   [Figure2](Figures/Filtros_comparados.png)
   
