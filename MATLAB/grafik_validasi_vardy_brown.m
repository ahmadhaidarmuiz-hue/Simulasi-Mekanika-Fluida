
%% ============================================================
% VALIDASI MODEL WATER HAMMER - VARDY-BROWN
%
% Grafik 1 : Perbandingan Python vs MATLAB
% Grafik 2 : Error Python terhadap MATLAB
% Grafik 3 : Validasi terhadap eksperimen jurnal
%
% Output:
% 1. grafik_1_python_vs_matlab.png
% 2. grafik_2_error_python_matlab.png
% 3. grafik_3_validasi_eksperimen.png
% 4. hasil_validasi_python_matlab.csv
% 5. hasil_validasi_eksperimen.csv
% 6. data_perbandingan_eksperimen.csv
%
% Tidak membutuhkan Statistics Toolbox.
%% ============================================================

clear;
clc;
close all;

%% 1. MENENTUKAN FOLDER PROYEK

scriptDir = fileparts(mfilename('fullpath'));
projectDir = fileparts(scriptDir);

fprintf('\n============================================\n');
fprintf('VALIDASI WATER HAMMER VARDY-BROWN\n');
fprintf('============================================\n');

fprintf('Folder proyek: %s\n',projectDir);

%% 2. MENENTUKAN LOKASI FILE CSV

% Folder hasil simulasi Python
pythonResultsDir = fullfile(projectDir,'results');

% Folder hasil simulasi MATLAB
matlabResultsDir = fullfile(scriptDir, ...
    'results','vardy_brown');

% File Python Vardy-Brown
filePython = fullfile(pythonResultsDir, ...
    'pressure_history_vardy_brown.csv');

% File Python Quasi-steady
fileQuasi = fullfile(pythonResultsDir, ...
    'pressure_history_quasi_steady.csv');

% File MATLAB Vardy-Brown
fileMATLAB = fullfile(matlabResultsDir, ...
    'matlab_vardy_brown_results.csv');

% Data eksperimen jurnal
fileEksperimen = locateCsv(projectDir, ...
    'experimental_data*.csv');

%% 3. PEMERIKSAAN FILE

if ~isfile(filePython)
    error('File Python Vardy-Brown tidak ditemukan: %s',filePython);
end

if ~isfile(fileQuasi)
    error('File Python Quasi-steady tidak ditemukan: %s',fileQuasi);
end

if ~isfile(fileMATLAB)
    error('File MATLAB Vardy-Brown tidak ditemukan: %s',fileMATLAB);
end

if isempty(fileEksperimen)
    error('File experimental_data*.csv tidak ditemukan.');
end

fprintf('\nSEMUA FILE BERHASIL DITEMUKAN:\n');
fprintf('Python Vardy-Brown : %s\n',filePython);
fprintf('Python Quasi-steady: %s\n',fileQuasi);
fprintf('MATLAB Vardy-Brown : %s\n',fileMATLAB);
fprintf('Eksperimen jurnal  : %s\n',fileEksperimen);

%% 4. MEMBACA DATA CSV

dataPython = readtable(filePython);
dataMATLAB = readtable(fileMATLAB);
dataQuasi = readtable(fileQuasi);
dataEksperimen = readtable(fileEksperimen);

% Memastikan kolom yang diperlukan tersedia
requiredColumns = {'time_s','pressure_change_bar'};

checkColumns(dataPython,requiredColumns,'Python Vardy-Brown');
checkColumns(dataMATLAB,requiredColumns,'MATLAB Vardy-Brown');
checkColumns(dataQuasi,requiredColumns,'Python Quasi-steady');
checkColumns(dataEksperimen,requiredColumns,'Eksperimen jurnal');

% Mengambil data
tPython = dataPython.time_s(:);
pPython = dataPython.pressure_change_bar(:);

tMATLAB = dataMATLAB.time_s(:);
pMATLAB = dataMATLAB.pressure_change_bar(:);

tQuasi = dataQuasi.time_s(:);
pQuasi = dataQuasi.pressure_change_bar(:);

tEksperimen = dataEksperimen.time_s(:);
pEksperimen = dataEksperimen.pressure_change_bar(:);

% Memeriksa data
checkData(tPython,pPython,'Python Vardy-Brown');
checkData(tMATLAB,pMATLAB,'MATLAB Vardy-Brown');
checkData(tQuasi,pQuasi,'Python Quasi-steady');
checkData(tEksperimen,pEksperimen,'Eksperimen jurnal');

% Mengurutkan data berdasarkan waktu
[tPython,idx] = sort(tPython);
pPython = pPython(idx);

[tMATLAB,idx] = sort(tMATLAB);
pMATLAB = pMATLAB(idx);

[tQuasi,idx] = sort(tQuasi);
pQuasi = pQuasi(idx);

[tEksperimen,idx] = sort(tEksperimen);
pEksperimen = pEksperimen(idx);

fprintf('\nJUMLAH DATA YANG DIBACA:\n');
fprintf('Python Vardy-Brown : %d titik\n',length(tPython));
fprintf('MATLAB Vardy-Brown : %d titik\n',length(tMATLAB));
fprintf('Python Quasi-steady: %d titik\n',length(tQuasi));
fprintf('Eksperimen jurnal  : %d titik\n',length(tEksperimen));

%% 5. VALIDASI PYTHON VS MATLAB

% Menentukan rentang waktu yang sama
tAwal = max(min(tPython),min(tMATLAB));
tAkhir = min(max(tPython),max(tMATLAB));

idxMATLAB = tMATLAB >= tAwal & tMATLAB <= tAkhir;

tValid = tMATLAB(idxMATLAB);
pMATLABValid = pMATLAB(idxMATLAB);

% Interpolasi Python pada waktu MATLAB
pPythonValid = interp1(tPython,pPython,tValid,'linear');

% Menghitung error
errorPM = pPythonValid - pMATLABValid;

% Metrik validasi
RMSE_PM = sqrt(mean(errorPM.^2));
MAE_PM = mean(abs(errorPM));
Bias_PM = mean(errorPM);
MAX_ERROR_PM = max(abs(errorPM));

fprintf('\n============================================\n');
fprintf('HASIL VALIDASI PYTHON VS MATLAB\n');
fprintf('============================================\n');

fprintf('RMSE      : %.12e bar\n',RMSE_PM);
fprintf('MAE       : %.12e bar\n',MAE_PM);
fprintf('Bias      : %.12e bar\n',Bias_PM);
fprintf('Max Error : %.12e bar\n',MAX_ERROR_PM);

%% 6. GRAFIK 1 - PYTHON VS MATLAB

figure('Name','Python vs MATLAB', ...
    'Color','w','Position',[100 100 1100 650]);

plot(tValid,pMATLABValid,'b-', ...
    'LineWidth',1.5);

hold on;

plot(tValid,pPythonValid,'r--', ...
    'LineWidth',1.2);

grid on;
box on;

xlabel('Waktu (s)');
ylabel('Perubahan Tekanan (bar)');

title('Validasi Model Vardy-Brown: Python vs MATLAB');

legend('MATLAB Vardy-Brown', ...
       'Python Vardy-Brown', ...
       'Location','best');

xlim([tAwal tAkhir]);

set(gca,'FontSize',11);

saveas(gcf,fullfile(scriptDir, ...
    'grafik_1_python_vs_matlab.png'));

%% 7. GRAFIK 2 - ERROR PYTHON VS MATLAB

figure('Name','Error Python MATLAB', ...
    'Color','w','Position',[100 100 1100 650]);

plot(tValid,errorPM,'k-', ...
    'LineWidth',1.2);

hold on;

yline(0,'r--','LineWidth',1.2);

grid on;
box on;

xlabel('Waktu (s)');
ylabel('Error Tekanan (bar)');

title('Error Numerik Python terhadap MATLAB');

legend('Error Python - MATLAB', ...
       'Garis Referensi Nol', ...
       'Location','best');

xlim([tAwal tAkhir]);

set(gca,'FontSize',11);

saveas(gcf,fullfile(scriptDir, ...
    'grafik_2_error_python_matlab.png'));

%% 8. VALIDASI TERHADAP EKSPERIMEN JURNAL

% Batas waktu eksperimen
tMin = min(tEksperimen);
tMax = max(tEksperimen);

% Interpolasi hasil simulasi pada waktu eksperimen
pPythonExp = interp1(tPython,pPython, ...
    tEksperimen,'linear',NaN);

pMATLABExp = interp1(tMATLAB,pMATLAB, ...
    tEksperimen,'linear',NaN);

pQuasiExp = interp1(tQuasi,pQuasi, ...
    tEksperimen,'linear',NaN);

% Mengambil titik dengan data lengkap
validExp = isfinite(pPythonExp) & ...
           isfinite(pMATLABExp) & ...
           isfinite(pQuasiExp) & ...
           isfinite(pEksperimen);

tExpValid = tEksperimen(validExp);

pPythonExp = pPythonExp(validExp);
pMATLABExp = pMATLABExp(validExp);
pQuasiExp = pQuasiExp(validExp);
pEksperimenValid = pEksperimen(validExp);

if isempty(tExpValid)
    error('Tidak terdapat rentang waktu yang sama untuk validasi eksperimen.');
end

%% 9. MENGHITUNG ERROR TERHADAP EKSPERIMEN

errorPythonExp = pPythonExp - pEksperimenValid;
errorMATLABExp = pMATLABExp - pEksperimenValid;
errorQuasiExp = pQuasiExp - pEksperimenValid;

%% 10. MENGHITUNG METRIK VALIDASI

% RMSE
RMSE_Python = sqrt(mean(errorPythonExp.^2));
RMSE_MATLAB = sqrt(mean(errorMATLABExp.^2));
RMSE_Quasi = sqrt(mean(errorQuasiExp.^2));

% MAE
MAE_Python = mean(abs(errorPythonExp));
MAE_MATLAB = mean(abs(errorMATLABExp));
MAE_Quasi = mean(abs(errorQuasiExp));

% Bias
Bias_Python = mean(errorPythonExp);
Bias_MATLAB = mean(errorMATLABExp);
Bias_Quasi = mean(errorQuasiExp);

%% 11. KORELASI PEARSON MANUAL

% Python Vardy-Brown
x = pPythonExp(:);
y = pEksperimenValid(:);

dx = x - mean(x);
dy = y - mean(y);

denominator = sqrt(sum(dx.^2)*sum(dy.^2));

if denominator == 0
    R_Python = NaN;
else
    R_Python = sum(dx.*dy)/denominator;
end

% MATLAB Vardy-Brown
x = pMATLABExp(:);
y = pEksperimenValid(:);

dx = x - mean(x);
dy = y - mean(y);

denominator = sqrt(sum(dx.^2)*sum(dy.^2));

if denominator == 0
    R_MATLAB = NaN;
else
    R_MATLAB = sum(dx.*dy)/denominator;
end

% Python Quasi-steady
x = pQuasiExp(:);
y = pEksperimenValid(:);

dx = x - mean(x);
dy = y - mean(y);

denominator = sqrt(sum(dx.^2)*sum(dy.^2));

if denominator == 0
    R_Quasi = NaN;
else
    R_Quasi = sum(dx.*dy)/denominator;
end

%% 12. MENAMPILKAN HASIL VALIDASI

fprintf('\n============================================\n');
fprintf('VALIDASI TERHADAP EKSPERIMEN JURNAL\n');
fprintf('============================================\n');

fprintf('Rentang waktu : %.3f - %.3f s\n', ...
    min(tExpValid),max(tExpValid));

fprintf('Jumlah titik  : %d\n',length(tExpValid));

fprintf('\nPYTHON VARDY-BROWN\n');
fprintf('RMSE     : %.6f bar\n',RMSE_Python);
fprintf('MAE      : %.6f bar\n',MAE_Python);
fprintf('Bias     : %.6f bar\n',Bias_Python);
fprintf('Korelasi : %.6f\n',R_Python);

fprintf('\nMATLAB VARDY-BROWN\n');
fprintf('RMSE     : %.6f bar\n',RMSE_MATLAB);
fprintf('MAE      : %.6f bar\n',MAE_MATLAB);
fprintf('Bias     : %.6f bar\n',Bias_MATLAB);
fprintf('Korelasi : %.6f\n',R_MATLAB);

fprintf('\nPYTHON QUASI-STEADY\n');
fprintf('RMSE     : %.6f bar\n',RMSE_Quasi);
fprintf('MAE      : %.6f bar\n',MAE_Quasi);
fprintf('Bias     : %.6f bar\n',Bias_Quasi);
fprintf('Korelasi : %.6f\n',R_Quasi);

%% 13. GRAFIK 3 - VALIDASI EKSPERIMEN JURNAL

figure('Name','Validasi Eksperimen Jurnal', ...
    'Color','w','Position',[100 100 1100 650]);

plot(tExpValid,pEksperimenValid,'k-', ...
    'LineWidth',1.8);

hold on;

plot(tExpValid,pPythonExp,'b--', ...
    'LineWidth',1.3);

plot(tExpValid,pMATLABExp,'r:', ...
    'LineWidth',1.5);

plot(tExpValid,pQuasiExp,'m-.', ...
    'LineWidth',1.2);

grid on;
box on;

xlabel('Waktu (s)');
ylabel('Perubahan Tekanan (bar)');

title('Validasi Simulasi Water Hammer terhadap Data Eksperimen');

legend('Eksperimen Jurnal', ...
       'Python Vardy-Brown', ...
       'MATLAB Vardy-Brown', ...
       'Python Quasi-steady', ...
       'Location','best');

xlim([min(tExpValid) max(tExpValid)]);

set(gca,'FontSize',11);

saveas(gcf,fullfile(scriptDir, ...
    'grafik_3_validasi_eksperimen.png'));

%% 14. MENYIMPAN HASIL PYTHON-MATLAB

Model_PM = "Vardy-Brown Python vs MATLAB";

hasilPM = table(Model_PM,RMSE_PM,MAE_PM, ...
    Bias_PM,MAX_ERROR_PM);

writetable(hasilPM,fullfile(scriptDir, ...
    'hasil_validasi_python_matlab.csv'));

%% 15. MENYIMPAN HASIL VALIDASI EKSPERIMEN

Model = ["Python Vardy-Brown"; ...
         "MATLAB Vardy-Brown"; ...
         "Python Quasi-steady"];

RMSE = [RMSE_Python;RMSE_MATLAB;RMSE_Quasi];
MAE = [MAE_Python;MAE_MATLAB;MAE_Quasi];
Bias = [Bias_Python;Bias_MATLAB;Bias_Quasi];
Korelasi = [R_Python;R_MATLAB;R_Quasi];

hasilEksperimen = table(Model,RMSE,MAE,Bias,Korelasi);

writetable(hasilEksperimen,fullfile(scriptDir, ...
    'hasil_validasi_eksperimen.csv'));

%% 16. MENYIMPAN DATA PERBANDINGAN EKSPERIMEN

hasilPerbandingan = table( ...
    tExpValid, ...
    pEksperimenValid, ...
    pPythonExp, ...
    pMATLABExp, ...
    pQuasiExp, ...
    errorPythonExp, ...
    errorMATLABExp, ...
    errorQuasiExp, ...
    'VariableNames',{ ...
    'time_s', ...
    'experimental_bar', ...
    'python_vardy_brown_bar', ...
    'matlab_vardy_brown_bar', ...
    'python_quasi_steady_bar', ...
    'error_python_bar', ...
    'error_matlab_bar', ...
    'error_quasi_bar'});

writetable(hasilPerbandingan,fullfile(scriptDir, ...
    'data_perbandingan_eksperimen.csv'));

%% 17. RINGKASAN OUTPUT

fprintf('\n============================================\n');
fprintf('SELURUH PROSES VALIDASI SELESAI\n');
fprintf('============================================\n');

fprintf('\nEnam file berhasil disimpan di:\n%s\n',scriptDir);

fprintf('\n1. grafik_1_python_vs_matlab.png');
fprintf('\n2. grafik_2_error_python_matlab.png');
fprintf('\n3. grafik_3_validasi_eksperimen.png');
fprintf('\n4. hasil_validasi_python_matlab.csv');
fprintf('\n5. hasil_validasi_eksperimen.csv');
fprintf('\n6. data_perbandingan_eksperimen.csv\n');

fprintf('\n============================================\n');

%% ============================================================
% FUNGSI LOKAL
%% ============================================================

function fullPath = locateCsv(folder,pattern)

    fullPath = '';

    result = dir(fullfile(folder,'**',pattern));

    if ~isempty(result)
        fullPath = fullfile(result(1).folder, ...
            result(1).name);
    end

end

function checkColumns(data,requiredColumns,label)

    names = data.Properties.VariableNames;

    for k = 1:length(requiredColumns)

        if ~ismember(requiredColumns{k},names)
            error('Kolom %s tidak ditemukan pada data %s.', ...
                requiredColumns{k},label);
        end

    end

end

function checkData(t,p,label)

    if isempty(t) || isempty(p)
        error('Data %s kosong.',label);
    end

    if length(t) ~= length(p)
        error('Jumlah data waktu dan tekanan %s tidak sama.',label);
    end

    if any(~isfinite(t)) || any(~isfinite(p))
        error('Data %s mengandung NaN atau Inf.',label);
    end

    if length(unique(t)) ~= length(t)
        error('Data waktu %s memiliki nilai duplikat.',label);
    end

end
