%==========================================================================
%
% Función numero_Divergencias_Frecuencia:
%
% Función que representa el número de divergencias (NaN)
%  vs N (número de muestras) para distintos errores en frecuencia estimada.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - numeroMonteCarlo
%   - errorFrecuencia
%   - numeroNaN
%
%==========================================================================

function numero_Divergencias_Frecuencia(numeroMonteCarlo, errorFrecuencia, numeroNaN)

    figure('Name','Numero divergencias (NaN)');

    % Primer subplot:
    subplot(2,1,1);
    title(['Número divergencias (NaN) (Monte Carlo = ' num2str(numeroMonteCarlo)  ')']);
    hold on;
    for i = 1:length(errorFrecuencia)
        plot(3:1:length(numeroNaN(i,:)) + 2, numeroNaN(i,:), ...
        'LineWidth', 1.5, 'DisplayName', ['[' , num2str(errorFrecuencia(i)), '] Hz']);
    end
    xlabel("N (número de muestras Doppler)");
    ylabel("Número de divergencias (NaN)");

    % Forzar a MATLAB a mostrar los números del eje Y de forma natural (sin x10^4)
    ejes = gca;
    ejes.YAxis.Exponent = 0;
    
    leyenda = legend;
    leyenda.Title.String = 'Error satélite [frecuencia]';
    grid minor;

    set(gca, 'XMinorGrid', 'off', 'YMinorGrid', 'on', 'XGrid', 'on', ...
    'YGrid', 'off', 'GridLineWidth', 1.5, 'MinorGridLineWidth', 1);

    hold off;

    % Segundo subplot:
    subplot(2,1,2);
    title(['Porcentaje divergencias (NaN) (Monte Carlo = ' num2str(numeroMonteCarlo)  ')']);
    hold on;
    for i = 1:length(errorFrecuencia)
        plot(3:1:length(numeroNaN(i,:)) + 2, numeroNaN(i,:)*100/numeroMonteCarlo, ...
        'LineWidth', 1.5, 'DisplayName', ['[' , num2str(errorFrecuencia(i)), '] Hz']);
    end
    xlabel("N (número de muestras Doppler)");
    ylabel("Porcentaje de divergencias (NaN)");
    
    ytickformat('%g%%');
    
    leyenda = legend;
    leyenda.Title.String = 'Error satélite [frecuencia]';
    grid minor;

    set(gca, 'XMinorGrid', 'off', 'YMinorGrid', 'on', 'XGrid', 'on', ...
    'YGrid', 'off', 'GridLineWidth', 1.5, 'MinorGridLineWidth', 1);

    hold off;
end