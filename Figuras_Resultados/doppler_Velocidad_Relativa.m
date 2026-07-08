%==========================================================================
%
% Función doppler_Velocidad_Relativa:
%
% Función que sirve para representar la velocidad relativa y desplazamiento
% Doppler respecto al tiempo  entre emisor y satélite.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - sateliteDecidido
%   - desplazamientoDoppler
%   - velocidadRelativa
%   - tablaSatATPVD
%
%==========================================================================

function doppler_Velocidad_Relativa(sateliteDecidido, desplazamientoDoppler, velocidadRelativa, tablaSatATPVD)
    
    drawnow;
    % Figura y nombre:
    figure('Name',['Doppler y Velocidad Relativa Satélite ', num2str(sateliteDecidido)]);
    
    % Desplazamiento Doppler:
    subplot(2,1,1);
    plot(tablaSatATPVD{1,sateliteDecidido}{1}{1,1}{1}.Time, desplazamientoDoppler, 'LineWidth', 1.5,'DisplayName', 'Desplazamiento Doppler (Hz)');
    xlabel('Tiempo (hh:mm)');
    ylabel('Desplazamiento Doppler (Hz)');
    title(['Desplazamiento Doppler Satélite ', num2str(sateliteDecidido)]);
    grid minor;
    
    hold on;
    % Línea de PCA a 0 Hz (Point of Closest Approach):
    yline(0, '--black', 'Línea de 0 Hz (PCA)', 'LabelVerticalAlignment', 'bottom','DisplayName', 'Línea de 0 Hz (PCA)');

    % Sombreado verde tenue para Doppler positivo (Acercamiento)
    yregion(0, Inf, 'FaceColor', [0.85 0.95 0.85], 'FaceAlpha', 0.4, 'DisplayName', 'Acercamiento');

    % Sombreado rojo tenue para Doppler negativo (Alejamiento)
    yregion(-Inf, 0, 'FaceColor', [0.95 0.85 0.85], 'FaceAlpha', 0.4, 'DisplayName', 'Alejamiento');

    hold off;
    legend;


    % Velocidad relativa:
    subplot(2,1,2);

    plot(tablaSatATPVD{1,sateliteDecidido}{1}{1,1}{1}.Time, velocidadRelativa, 'r', 'LineWidth', 1.5, 'DisplayName', 'Velocidad Relativa (m/s)');
    xlabel('Tiempo (hh:mm)');
    ylabel('Velocidad Relativa (m/s)');
    title(['Velocidad Relativa Satélite ', num2str(sateliteDecidido)]);
    grid minor;

    hold on;
    % Línea de PCA a 0 Hz (Point of Closest Approach):
    yline(0, '--black', 'Línea de 0 Hz (PCA)', 'LabelVerticalAlignment', 'bottom', 'DisplayName', 'Línea de 0 Hz (PCA)');

    % Sombreado verde tenue para Doppler positivo (Acercamiento)
    yregion(0, Inf, 'FaceColor', [0.85 0.95 0.85], 'FaceAlpha', 0.4, 'DisplayName', 'Acercamiento');

    % Sombreado rojo tenue para Doppler negativo (Alejamiento)
    yregion(-Inf, 0, 'FaceColor', [0.95 0.85 0.85], 'FaceAlpha', 0.4, 'DisplayName', 'Alejamiento');

    hold off;
    legend;

end