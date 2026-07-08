%==========================================================================
%
% Función escenario_Final:
%
% Función que representa el escenario final para una ejecución 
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
%   - ECEFDecididoFinal
%   - ECEFNoDecidioFinal
%   - emisorECEF
%
%==========================================================================

function escenario_Final(modoEjecucion, imagenViaLactea, imagenTierra, constante, tablaSatTPV, sateliteDecidido1, sateliteDecidido2, tablaSatATPVD, ECEFDecididoFinal, ECEFNoDecidioFinal, emisorECEF)
    
    % Opciones de Planet3D:
    opts3.FaceAlpha = 0.35;
    drawnow;

    % Se crea la figura:
    figure('Name','Escenario final');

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
        tablaSatTPV{1,sateliteDecidido2}{1}.Posiciones(:,3),'Color',[0.5490,0.0824,0.0824], 'LineWidth',1.5);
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

    % Se representa el punto real decidido como un círculo morado:
    plot3(ECEFDecididoFinal(1),ECEFDecididoFinal(2),ECEFDecididoFinal(3), 'o', LineWidth=1.75, MarkerSize=12, MarkerEdgeColor="m");

    % Línea superficie-punto real:
    aux1 = eceftolatlonalt(ECEFDecididoFinal, constante);
    aux1(3) = 0; 
    aux1 = latlonalttoecef(aux1, constante);
    plot3([aux1(1) ECEFDecididoFinal(1)], [aux1(2) ECEFDecididoFinal(2)], ...
    [aux1(3) ECEFDecididoFinal(3)], '-', 'color', "m", 'LineWidth',1.5);

    % Si modoEjecucion = 1, es decir, se ha seleccionado resolver con un
    % satélite, se dibuja el punto espejo. Para dos satélites no es necesario:
    if modoEjecucion == 1
        % Se representa el punto espejo decidido como un cuadrado rojo:
        plot3(ECEFNoDecidioFinal(1),ECEFNoDecidioFinal(2),ECEFNoDecidioFinal(3), 'square', LineWidth=1.75, MarkerSize=12, MarkerEdgeColor="r");

        % Línea superficie-punto espejo:
        aux2 = eceftolatlonalt(ECEFNoDecidioFinal, constante);
        aux2(3) = 0; 
        aux2 = latlonalttoecef(aux2, constante);
        plot3([aux2(1) ECEFNoDecidioFinal(1)], [aux2(2) ECEFNoDecidioFinal(2)], ...
        [aux2(3) ECEFNoDecidioFinal(3)], '-', 'color', "r", 'LineWidth',1.5);
    end

    % Se representa la ubicación real del emisor como una estrella verde:
    plot3(emisorECEF(1),emisorECEF(2),emisorECEF(3), 'pentagram', MarkerSize=12, MarkerEdgeColor="black", MarkerFaceColor="green");
    title("Escenario final:", 'color','black');

    % Se representan las leyendas:
    if modoEjecucion == 2
        legend('', ['Satélite ', num2str(sateliteDecidido1)], ['Satélite ', num2str(sateliteDecidido2)], ...
            ['Visual al emisor Satélite ', num2str(sateliteDecidido1)], ['Visual al emisor Satélite ', num2str(sateliteDecidido2)], ...
            'Punto real decidido', '', 'Ubicación real del emisor');
    else
        legend('', ['Satélite ', num2str(sateliteDecidido1)], 'Visual al emisor', 'Punto real decidido', '', 'Punto espejo decidido', '', 'Ubicación real del emisor');
    end

    view(emisorECEF);

    hold off;

end

