%==========================================================================
%
% Función equivocaciones_Real_Espejo:
%
% Función que representa el número de equivocaciones entre el punto real y 
% espejo vs N (número de muestras) para distintos errores de posición y 
% velocidad de órbita.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - numeroMonteCarlo
%   - errores
%   - equivocacionAcumuladaFinal
%
%==========================================================================

function equivocaciones_Real_Espejo(numeroMonteCarlo, errores, equivocacionAcumuladaFinal)

    figure('Name','Equivocaciones Real-Espejo');

    % Primer subplot:
    subplot(2,1,1);
    title(['Número equivocaciones Real-Espejo (Monte Carlo = ' num2str(numeroMonteCarlo)  ')']);
    hold on;
    for i = 1:length(errores)
        plot(3:1:length(equivocacionAcumuladaFinal(i,:)) + 2, equivocacionAcumuladaFinal(i,:),...
        'LineWidth', 1.5, 'DisplayName', ['[' , num2str(errores(i, 1)), ', ', num2str(errores(i, 2)), '] m y m/s']);
    end
    xlabel("N (número de muestras Doppler)");
    ylabel("Número de equivocaciones Real-Espejo");

    % Forzar a MATLAB a mostrar los números del eje Y de forma natural (sin x10^4)
    ejes = gca;
    ejes.YAxis.Exponent = 0;
    
    leyenda = legend;
    leyenda.Title.String = 'Error satélite [posición, velocidad]';
    grid minor;

    set(gca, 'XMinorGrid', 'off', 'YMinorGrid', 'on', 'XGrid', 'on', ...
    'YGrid', 'off', 'GridLineWidth', 1.5, 'MinorGridLineWidth', 1)

    hold off;
    % Segundo subplot:
    subplot(2,1,2);
    title(['Porcentaje equivocaciones Real-Espejo (Monte Carlo = ' num2str(numeroMonteCarlo)  ')']);
    hold on;
    for i = 1:length(errores)
        plot(3:1:length(equivocacionAcumuladaFinal(i,:)) + 2, equivocacionAcumuladaFinal(i,:)*100/numeroMonteCarlo, ...
        'LineWidth', 1.5, 'DisplayName', ['[' , num2str(errores(i, 1)), ', ', num2str(errores(i, 2)), '] m y m/s']);
    end
    xlabel("N (número de muestras Doppler)");
    ylabel("Porcentaje de equivocaciones Real-Espejo");
    
    ytickformat('%g%%') 
    
    leyenda = legend;
    leyenda.Title.String = 'Error satélite [posición, velocidad]';
    grid minor;

    set(gca, 'XMinorGrid', 'off', 'YMinorGrid', 'on', 'XGrid', 'on', ...
    'YGrid', 'off', 'GridLineWidth', 1.5, 'MinorGridLineWidth', 1);

    hold off;

end