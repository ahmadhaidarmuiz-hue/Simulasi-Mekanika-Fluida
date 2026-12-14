
%% ============================================================
% PYTHON - MATLAB VALIDATION
% WATER HAMMER SIMULATION
%
% Comparison:
% Python MOC vs MATLAB MOC
% Friction model: Quasi-steady
%
% Metrics:
% RMSE, MAE, Bias, Correlation
%
% ============================================================

clear;
clc;
close all;

fprintf('\n');
fprintf('====================================================\n');
fprintf('       PYTHON - MATLAB VALIDATION\n');
fprintf('====================================================\n');

%% 1. PROJECT DIRECTORIES

matlabFolder = pwd;
projectFolder = fileparts(matlabFolder);

pythonFile = fullfile( ...
    projectFolder, ...
    'results', ...
    'pressure_history_quasi_steady.csv');

matlabFile = fullfile( ...
    matlabFolder, ...
    'results', ...
    'matlab_moc_results.csv');

outputFolder = fullfile( ...
    matlabFolder, ...
    'results', ...
    'validation');

if ~exist(outputFolder,'dir')
    mkdir(outputFolder);
end

%% 2. CHECK INPUT FILES

if ~isfile(pythonFile)
    error('Python CSV tidak ditemukan: %s',pythonFile);
end

if ~isfile(matlabFile)
    error('MATLAB CSV tidak ditemukan: %s',matlabFile);
end

%% 3. READ DATA

dataPython = readtable(pythonFile);
dataMATLAB = readtable(matlabFile);

requiredPython = { ...
    'time_s', ...
    'pressure_change_bar'};

requiredMATLAB = { ...
    'time_s', ...
    'pressure_change_bar'};

if ~all(ismember(requiredPython, ...
        dataPython.Properties.VariableNames))

    error('Kolom waktu atau tekanan pada CSV Python tidak sesuai.');

end

if ~all(ismember(requiredMATLAB, ...
        dataMATLAB.Properties.VariableNames))

    error('Kolom waktu atau tekanan pada CSV MATLAB tidak sesuai.');

end

timePython = dataPython.time_s;
pressurePython = dataPython.pressure_change_bar;

timeMATLAB = dataMATLAB.time_s;
pressureMATLAB = dataMATLAB.pressure_change_bar;

%% 4. REMOVE INVALID DATA

validPython = isfinite(timePython) & ...
              isfinite(pressurePython);

validMATLAB = isfinite(timeMATLAB) & ...
              isfinite(pressureMATLAB);

timePython = timePython(validPython);
pressurePython = pressurePython(validPython);

timeMATLAB = timeMATLAB(validMATLAB);
pressureMATLAB = pressureMATLAB(validMATLAB);

% Ensure unique and ascending time values

[timePython,idxP] = unique(timePython);
pressurePython = pressurePython(idxP);

[timeMATLAB,idxM] = unique(timeMATLAB);
pressureMATLAB = pressureMATLAB(idxM);

%% 5. DETERMINE COMMON TIME INTERVAL

startTime = max(min(timePython),min(timeMATLAB));

endTime = min(max(timePython),max(timeMATLAB));

if endTime <= startTime
    error('Tidak ditemukan interval waktu yang sama.');
end

commonMask = timeMATLAB >= startTime & ...
             timeMATLAB <= endTime;

comparisonTime = timeMATLAB(commonMask);

pressureMATLABCommon = pressureMATLAB(commonMask);

%% 6. INTERPOLATE PYTHON DATA

pressurePythonInterpolated = interp1( ...
    timePython, ...
    pressurePython, ...
    comparisonTime, ...
    'linear');

%% 7. CALCULATE ERROR

errorPressure = ...
    pressureMATLABCommon-pressurePythonInterpolated;

absoluteError = abs(errorPressure);

RMSE = sqrt(mean(errorPressure.^2));

MAE = mean(absoluteError);

Bias = mean(errorPressure);

MaxAbsoluteError = max(absoluteError);

%% 8. CORRELATION

correlationMatrix = corrcoef( ...
    pressurePythonInterpolated, ...
    pressureMATLABCommon);

if all(size(correlationMatrix)==[2 2])

    correlation = correlationMatrix(1,2);

else

    correlation = NaN;

end

%% 9. MAXIMUM AND MINIMUM COMPARISON

PmaxPython = max(pressurePython);
PminPython = min(pressurePython);

PmaxMATLAB = max(pressureMATLAB);
PminMATLAB = min(pressureMATLAB);

%% 10. DISPLAY RESULTS

fprintf('\n');
fprintf('====================================================\n');
fprintf('              VALIDATION RESULTS\n');
fprintf('====================================================\n');

fprintf('Python data points : %d\n',length(timePython));
fprintf('MATLAB data points : %d\n',length(timeMATLAB));

fprintf('Compared points    : %d\n',length(comparisonTime));

fprintf('\nPRESSURE EXTREMES\n');

fprintf('Python maximum  : %.6f bar\n',PmaxPython);
fprintf('MATLAB maximum  : %.6f bar\n',PmaxMATLAB);

fprintf('Python minimum  : %.6f bar\n',PminPython);
fprintf('MATLAB minimum  : %.6f bar\n',PminMATLAB);

fprintf('\nERROR METRICS\n');

fprintf('RMSE             : %.8f bar\n',RMSE);
fprintf('MAE              : %.8f bar\n',MAE);
fprintf('Bias             : %.8f bar\n',Bias);
fprintf('Maximum error    : %.8f bar\n',MaxAbsoluteError);

fprintf('Correlation      : %.8f\n',correlation);

%% 11. SAVE COMPARISON DATA

comparisonTable = table( ...
    comparisonTime, ...
    pressurePythonInterpolated, ...
    pressureMATLABCommon, ...
    errorPressure, ...
    absoluteError, ...
    'VariableNames',{ ...
    'time_s', ...
    'pressure_python_bar', ...
    'pressure_matlab_bar', ...
    'error_bar', ...
    'absolute_error_bar'});

writetable( ...
    comparisonTable, ...
    fullfile(outputFolder,'python_matlab_comparison.csv'));

%% 12. SAVE VALIDATION METRICS

metricName = { ...
    'Python maximum pressure'; ...
    'MATLAB maximum pressure'; ...
    'Python minimum pressure'; ...
    'MATLAB minimum pressure'; ...
    'RMSE'; ...
    'MAE'; ...
    'Bias'; ...
    'Maximum absolute error'; ...
    'Correlation'};

metricValue = [ ...
    PmaxPython; ...
    PmaxMATLAB; ...
    PminPython; ...
    PminMATLAB; ...
    RMSE; ...
    MAE; ...
    Bias; ...
    MaxAbsoluteError; ...
    correlation];

metricUnit = { ...
    'bar'; ...
    'bar'; ...
    'bar'; ...
    'bar'; ...
    'bar'; ...
    'bar'; ...
    'bar'; ...
    'bar'; ...
    'dimensionless'};

metricsTable = table( ...
    metricName, ...
    metricValue, ...
    metricUnit, ...
    'VariableNames',{ ...
    'Metric', ...
    'Value', ...
    'Unit'});

writetable( ...
    metricsTable, ...
    fullfile(outputFolder,'validation_metrics.csv'));

%% 13. PLOT PYTHON VS MATLAB

figure( ...
    'Color','w', ...
    'Name','Python MATLAB Pressure Comparison');

plot( ...
    timePython, ...
    pressurePython, ...
    'b-', ...
    'LineWidth',1.1);

hold on;

plot( ...
    timeMATLAB, ...
    pressureMATLAB, ...
    'r--', ...
    'LineWidth',1.1);

grid on;
box on;

xlabel('Time, t (s)');
ylabel('Pressure change, \Delta p (bar)');

title('Python vs MATLAB - Water Hammer MOC');

legend( ...
    'Python Quasi-steady', ...
    'MATLAB Quasi-steady', ...
    'Location','best');

xlim([startTime endTime]);

saveas( ...
    gcf, ...
    fullfile(outputFolder,'python_matlab_comparison.png'));

%% 14. PLOT ERROR

figure( ...
    'Color','w', ...
    'Name','Python MATLAB Error');

plot( ...
    comparisonTime, ...
    errorPressure, ...
    'k-', ...
    'LineWidth',1.0);

hold on;

yline(0,'r--');

grid on;
box on;

xlabel('Time, t (s)');
ylabel('Pressure error (bar)');

title('Difference Between MATLAB and Python');

saveas( ...
    gcf, ...
    fullfile(outputFolder,'python_matlab_error.png'));

%% 15. FINISH

fprintf('\n');
fprintf('====================================================\n');
fprintf('VALIDATION FILES SAVED SUCCESSFULLY\n');
fprintf('Output folder:\n%s\n',outputFolder);
fprintf('====================================================\n');

disp('PYTHON - MATLAB VALIDATION COMPLETED');
