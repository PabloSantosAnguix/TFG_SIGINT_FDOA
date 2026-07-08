%==========================================================================
%
% Función escenario_Inicial:
%
% Función que representa el escenario inicial para una ejecución 
% detallada de un satélite sin errores.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - modoEjecucion
%   - imagenViaLactea
%   - imagenTierra
%   - constante
%   - tablaSatTPV
%   - sateliteDecidido1
%   - sateliteDecidido2
%   - tablaSatATPVD
%   - emisorECEF
%
%==========================================================================

function escenario_Inicial(modoEjecucion, imagenViaLactea, imagenTierra, constante, tablaSatTPV, sateliteDecidido1, sateliteDecidido2, tablaSatATPVD, emisorECEF)
    
    % Opciones de Planet3D:
    opts3.FaceAlpha = 1;
    drawnow;

    % Se crea la figura:
    figure('Name','Escenario inicial');

    % Creación del background y planeta:
    background('Via Lactea', imagenViaLactea);
    hold on;
    planet3D(imagenTierra, constante, opts3);

    % Se representa la órbita:
    plot3(tablaSatTPV{1,sateliteDecidido1}{1}.Posiciones(:,1),tablaSatTPV{1,sateliteDecidido1}{1}.Posiciones(:,2), ...
        tablaSatTPV{1,sateliteDecidido1}{1}.Posiciones(:,3),'Color',[0.5490,0.0824,0.0824], 'LineWidth',1.5);

    % Si modoEjecucion = 2, es decir, se ha seleccionado resolver con dos
    % satélites, se dibuja la órbita del segundo satélite:
    if modoEjecucion == 2
        plot3(tablaSatTPV{1,sateliteDecidido2}{1}.Posiciones(:,1),tablaSatTPV{1,sateliteDecidido2}{1}.Posiciones(:,2), ...
        tablaSatTPV{1,sateliteDecidido2}{1}.Posiciones(:,3),'Color','#ff7b00', 'LineWidth',1.5);
    end

    % Se representan en verde las posiciones del satélite con visual al emisor,
    % utilizadas en el análisis FDOA:
    plot3(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}.Posiciones(:,1),tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}.Posiciones(:,2), ...
        tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}.Posiciones(:,3),'Color',"green",'LineWidth',1.5);

    % Si modoEjecucion = 2, es decir, se ha seleccionado resolver con dos
    % satélites, se dibuja la visual al emisor del segundo satélite:
    if modoEjecucion == 2
        plot3(tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1}.Posiciones(:,1),tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1}.Posiciones(:,2), ...
        tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1}.Posiciones(:,3),'Color',"blue",'LineWidth',1.5)
    end

    % Se representa la ubicación real del emisor como una estrella verde:
    plot3(emisorECEF(1),emisorECEF(2),emisorECEF(3), 'pentagram', MarkerSize=12, MarkerEdgeColor="black", MarkerFaceColor="green");
    title("Escenario inicial:", 'color','black');

    % Se representan las leyendas:
    if modoEjecucion == 2
        legend('', ['Satélite ', num2str(sateliteDecidido1)], ['Satélite ', num2str(sateliteDecidido2)], ...
            ['Visual al emisor Satélite ', num2str(sateliteDecidido1)], ['Visual al emisor Satélite ', num2str(sateliteDecidido2)], ...
            'Ubicación real del emisor');
    else
        legend('', ['Satélite ', num2str(sateliteDecidido1)], 'Visual al emisor', 'Ubicación real del emisor');
    end

    % Se pone luz y cambia de cámara al escenario:
    light('Position',[tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}.Posiciones(1,1),tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}.Posiciones(1,2),tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}.Posiciones(1,3)]);
    view(emisorECEF);

    hold off;

end