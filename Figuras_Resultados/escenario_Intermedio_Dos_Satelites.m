%==========================================================================
%
% Función escenario_Intermedio_Dos_Satelites:
%
% Función que representa el escenario intermedio para resolución de punto
% real y espejo con dos satélites: Representa el punto emisor, órbitas, y
% los dos posibles puntos para cada satélite.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - constante
%   - imagenViaLactea
%   - imagenTierra
%   - tablaSatTPV
%   - tablaSatATPVD
%   - ECEFPosible1Sat1
%   - ECEFPosible2Sat1
%   - ECEFPosible1Sat2
%   - ECEFPosible2Sat2
%   - emisorECEF
%   - sateliteDecidido1
%   - sateliteDecidido2
%
%==========================================================================

function escenario_Intermedio_Dos_Satelites(constante, imagenViaLactea, imagenTierra, tablaSatTPV, tablaSatATPVD, ECEFPosible1Sat1, ECEFPosible2Sat1, ECEFPosible1Sat2, ECEFPosible2Sat2, emisorECEF, sateliteDecidido1, sateliteDecidido2)
    
    % Creación de la figura:
    opts3.FaceAlpha = 0.5;
    drawnow;
    figure('Name','Escenario intermedio 2 satélites');
    background('Via Lactea', imagenViaLactea);
    hold on;
    planet3D(imagenTierra, constante, opts3);

    % Se representan las dos órbitas:
    plot3(tablaSatTPV{1,sateliteDecidido1}{1}.Posiciones(:,1),tablaSatTPV{1,sateliteDecidido1}{1}.Posiciones(:,2), ...
        tablaSatTPV{1,sateliteDecidido1}{1}.Posiciones(:,3),'Color',[0.5490,0.0824,0.0824], 'LineWidth',1.5);
    plot3(tablaSatTPV{1,sateliteDecidido2}{1}.Posiciones(:,1),tablaSatTPV{1,sateliteDecidido2}{1}.Posiciones(:,2), ...
        tablaSatTPV{1,sateliteDecidido2}{1}.Posiciones(:,3),'Color',[0.5490,0.0824,0.0824], 'LineWidth',1.5);

    % Se representan en verde-azul las posiciones de los dos satélites con 
    % visual al emisor, utilizadas en el análisis FDOA:
    plot3(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}.Posiciones(:,1),tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}.Posiciones(:,2), ...
        tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}.Posiciones(:,3),'Color',"green",'LineWidth',1.5);
    plot3(tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1}.Posiciones(:,1),tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1}.Posiciones(:,2), ...
        tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1}.Posiciones(:,3),'Color',"blue",'LineWidth',1.5)

    % Punto posible 1 hallado por el satélite 1:
    plot3(ECEFPosible1Sat1(1),ECEFPosible1Sat1(2),ECEFPosible1Sat1(3), '+', LineWidth=1.75, MarkerSize=12, MarkerEdgeColor="#ffdd00");

    % Línea superficie-punto posible 1 satélite 1:
    aux1 = eceftolatlonalt(ECEFPosible1Sat1, constante);
    aux1(3) = 0; 
    aux1 = latlonalttoecef(aux1, constante);
    plot3([aux1(1) ECEFPosible1Sat1(1)], [aux1(2) ECEFPosible1Sat1(2)], ...
    [aux1(3) ECEFPosible1Sat1(3)], '-', 'color', "#ffdd00", 'LineWidth',1.75);

    % Punto posible 2 hallado por el satélite 1:
    plot3(ECEFPosible2Sat1(1),ECEFPosible2Sat1(2),ECEFPosible2Sat1(3), '+', LineWidth=1.75, MarkerSize=12, MarkerEdgeColor="#ffdd00");

    % Línea superficie-punto posible 2 satélite 1:
    aux2 = eceftolatlonalt(ECEFPosible2Sat1, constante);
    aux2(3) = 0; 
    aux2 = latlonalttoecef(aux2, constante);
    plot3([aux2(1) ECEFPosible2Sat1(1)], [aux2(2) ECEFPosible2Sat1(2)], ...
    [aux2(3) ECEFPosible2Sat1(3)], '-', 'color', "#ffdd00", 'LineWidth',1.75);

    % Punto posible 1 hallado por el satélite 2:
    plot3(ECEFPosible1Sat2(1),ECEFPosible1Sat2(2),ECEFPosible1Sat2(3), 'x', LineWidth=1.75, MarkerSize=12, MarkerEdgeColor="#ffdd00");

    % Línea superficie-punto posible 1 satélite 2:
    aux3 = eceftolatlonalt(ECEFPosible1Sat2, constante);
    aux3(3) = 0; 
    aux3 = latlonalttoecef(aux3, constante);
    plot3([aux3(1) ECEFPosible1Sat2(1)], [aux3(2) ECEFPosible1Sat2(2)], ...
    [aux3(3) ECEFPosible1Sat2(3)], '-', 'color', "#ffdd00", 'LineWidth',1.75);

    % Punto posible 2 hallado por el satélite 2:
    plot3(ECEFPosible2Sat2(1),ECEFPosible2Sat2(2),ECEFPosible2Sat2(3), 'x', LineWidth=1.75, MarkerSize=12, MarkerEdgeColor="#ffdd00");

    % Línea superficie-punto posible 2 satélite 2:
    aux4 = eceftolatlonalt(ECEFPosible2Sat2, constante);
    aux4(3) = 0; 
    aux4 = latlonalttoecef(aux4, constante);
    plot3([aux4(1) ECEFPosible2Sat2(1)], [aux4(2) ECEFPosible2Sat2(2)], ...
    [aux4(3) ECEFPosible2Sat2(3)], '-', 'color', "#ffdd00", 'LineWidth',1.75);

    % Se representa la ubicación real del emisor como un rombo morado:
    plot3(emisorECEF(1),emisorECEF(2),emisorECEF(3), 'diamond', LineWidth=1.5, MarkerSize=16, MarkerEdgeColor="m");
    title("Escenario intermedio 2 satélites:", 'color', 'black');
    
    % Leyenda:
    legend('', ['Satélite ', num2str(sateliteDecidido1)], ['Satélite ', num2str(sateliteDecidido2)], ...
        ['Visual al emisor Satélite ', num2str(sateliteDecidido1)], ['Visual al emisor Satélite ', num2str(sateliteDecidido2)], ...
        ['Punto posible 1 - Satélite ', num2str(sateliteDecidido1)], "", ['Punto posible 2 - Satélite ', num2str(sateliteDecidido1)], "", ...
        ['Punto posible 1 - Satélite ', num2str(sateliteDecidido2)], "", ['Punto posible 2 - Satélite ', num2str(sateliteDecidido2)], "", ...
        'Ubicación real del emisor');

    view(emisorECEF);

    hold off;

end

