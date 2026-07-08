%==========================================================================
%
% Función error_Medio_Geoloc_Frec:
%
% Función que representa el error medio (metros) vs N (número de muestras) 
% para distintos errores en frecuencia.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - numeroMonteCarlo
%   - errorFrecuencia
%   - distanciaDecididaFinal
%   - modoBienDecididos
%==========================================================================

function error_Medio_Geoloc_Frec(numeroMonteCarlo, errorFrecuencia, distanciaDecididaFinal, modoBienDecididos)

    if modoBienDecididos

        % Creación de la figura:
        figure('Name','Error medio frecuencia bien decididos P90');
    
        % Título:
        title(['Error medio bien decididos P90 en geolocalización con error en frecuencia (Monte Carlo = ' num2str(numeroMonteCarlo)  ')']);

    else

        % Creación de la figura:
        figure('Name','Error medio frecuencia total');

        % Título:
        title(['Error medio total en geolocalización con error en frecuencia (Monte Carlo = ' num2str(numeroMonteCarlo)  ')']);

    end

    hold on;

    % Creación de las curvas de error medio:
    for i = 1:length(errorFrecuencia)
        plot(3:1:length(distanciaDecididaFinal(i,:)) + 2, distanciaDecididaFinal(i,:), 'LineWidth', 1.25, 'DisplayName', ['[' , num2str(errorFrecuencia(i)), '] Hz']);
    end

    % Etiquetas:
    xlabel("N (número de muestras Doppler)");
    ylabel("Error medio en geolocalización (metros)");

    % Forzar a MATLAB a mostrar los números del eje Y de forma natural (sin x10^4)
    ejes = gca;
    ejes.YAxis.Exponent = 0;

    % Leyenda de la gráfica:
    leyenda = legend;
    leyenda.Title.String = 'Error satélite [frecuencia]';

    grid minor;

    set(gca, 'XMinorGrid', 'off', 'YMinorGrid', 'on', 'XGrid', 'on', ...
    'YGrid', 'off', 'GridLineWidth', 1.5, 'MinorGridLineWidth', 1);

    hold off;
    
end