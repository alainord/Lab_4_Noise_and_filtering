%% Lab 4: Noise and Filtering
close all; clear; clc;

%% 0) Imagen base (escala de grises doble precisión)
Irgb = imread('peppers.png');              % Usa la imagen estándar de MATLAB
I = im2double(rgb2gray(Irgb));             % [0,1] en double

%% 1) Añadir distintos tipos de ruido
sigma2 = 0.01;                             % varianza del ruido gaussiano
d_sp   = 0.05;                             % densidad de sal & pimienta (5%)
I_gauss = imnoise(I, 'gaussian', 0, sigma2);
I_sp    = imnoise(I, 'salt & pepper', d_sp);

figure('Name','Noises','Color','w'); 
montage({I, I_gauss, I_sp}, 'Size', [1 3]);
title('Original | Gaussian noise | Salt & pepper noise');

%% 2) Métricas simples: MSE, SNR y PSNR
[mse_gauss, snr_gauss, psnr_gauss] = img_metrics(I, I_gauss);
[mse_sp,    snr_sp,    psnr_sp   ] = img_metrics(I, I_sp);

fprintf('=== Métricas con ruido ===\n');
fprintf('Gaussian:  MSE = %.4f | SNR = %.2f dB | PSNR = %.2f dB\n', mse_gauss, snr_gauss, psnr_gauss);
fprintf('S&P:       MSE = %.4f | SNR = %.2f dB | PSNR = %.2f dB\n\n', mse_sp, snr_sp, psnr_sp);

%% 3) Filtrado lineal (media y gaussiano)
h_avg   = fspecial('average', 3);          % Filtro de media 3x3
I_avg_gauss = imfilter(I_gauss, h_avg, 'replicate');
I_avg_sp    = imfilter(I_sp,    h_avg, 'replicate');

h_gauss = fspecial('gaussian', [3 3], 0.7);
I_gf_gauss  = imfilter(I_gauss, h_gauss, 'replicate'); % Gauss -> Gauss
I_gf_sp     = imfilter(I_sp,    h_gauss, 'replicate'); % Gauss -> S&P

%% 4) Filtrado no lineal (mediana)
I_med_gauss = medfilt2(I_gauss, [3 3]);
I_med_sp    = medfilt2(I_sp,    [3 3]);

figure('Name','Filtros comparados','Color','w');
montage({I_avg_sp, I_med_sp, I_avg_gauss, I_med_gauss}, 'Size', [2 2]);
title('Arriba: Avg vs Median (S&P) | Abajo: Avg vs Median (Gaussian)');

%% 5) Comparar métricas después de filtrar (todas las combinaciones)
names = { ...
  'Avg on Gaussian', 'Gaussian on Gaussian', 'Median on Gaussian', ...
  'Avg on S&P',      'Gaussian on S&P',      'Median on S&P'};

imgs  = { ...
  I_avg_gauss, I_gf_gauss, I_med_gauss, ...
  I_avg_sp,    I_gf_sp,    I_med_sp };

res = zeros(numel(imgs), 3); % MSE, SNR, PSNR

for k = 1:numel(imgs)
    [mse_, snr_, psnr_] = img_metrics(I, imgs{k});
    res(k,:) = [mse_, snr_, psnr_];
end

% Mostrar en consola
fprintf('=== Métricas tras filtrar ===\n');
for k = 1:numel(imgs)
    fprintf('%-20s | MSE = %.4f | SNR = %.2f dB | PSNR = %.2f dB\n', ...
        names{k}, res(k,1), res(k,2), res(k,3));
end
fprintf('\n');

% Tabla bonita (si tienes MATLAB reciente con table)
try
    T = table(names', res(:,1), res(:,2), res(:,3), ...
        'VariableNames', {'Caso','MSE','SNR_dB','PSNR_dB'});
    disp(T);
catch
    % En Octave o MATLAB sin table, ya imprimimos arriba
end

%% 6) Reflexiones (respuestas breves para tu README)
% - ¿Qué ruido elimina mejor la mediana? -> Sal y pimienta, porque la mediana
%   es robusta a outliers y suprime impulsos (pixeles 0/1) sin difundirlos.
% - ¿Por qué el filtrado lineal emborrona bordes? -> Porque promedia localmente
%   (convolución), mezclando intensidades de regiones distintas -> suaviza
%   cambios bruscos (bordes), reduciendo el detalle/contraste.
% - ¿Cómo diseñar filtros adaptativos que preserven detalle?
%   * Adaptar el peso según varianza local (más suavizado en zonas planas,
%     menos en bordes).
%   * Bilateral/Guided filters (pesos dependen de distancia y diferencia de
%     intensidad) preservan bordes.
%   * Mediana adaptativa (ventana que cambia de tamaño).
%   * Detección de bordes + filtrado selectivo (edge-aware).

%% ====== Funciones auxiliares ======
function [mse, snr_db, psnr_db] = img_metrics(Iref, Iest)
    % Iref, Iest en [0,1], double
    diff = Iref - Iest;
    mse = mean(diff(:).^2);
    % SNR = 10*log10( sum(Iref.^2) / sum((Iref-Iest).^2) )
    num = sum(Iref(:).^2) + eps;
    den = sum(diff(:).^2) + eps;
    snr_db = 10*log10(num/den);
    % PSNR respecto a rango [0,1]
    if mse == 0
        psnr_db = Inf;
    else
        MAXI = 1;
        psnr_db = 10*log10(MAXI^2 / mse);
    end
end
