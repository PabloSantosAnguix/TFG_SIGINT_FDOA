%==========================================================================
%
% Función actualizaciones_u:
%
% Función que sirve para representar las actualizaciones de "u" para un
% punto del Grid dado.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - tablaSatATPVD
%   - constante
%   - latGeoplot
%   - lonGeoplot
%   - LLAFinal
%   - emisorLLA
%   - puntoGrid
%   - numeroIteracion
%   - n
%   - sateliteDecidido
%   - espaciadoMaximo
%
%==========================================================================

function actualizaciones_u(tablaSatATPVD,constante, latGeoplot, lonGeoplot, LLAFinal, emisorLLA, puntoGrid, numeroIteracion, n, sateliteDecidido, espaciadoMaximo)

    % Se representa el recorrido de las actualizaciones de "u":
    n(numeroIteracion+1) = "";
    etiquetas = strings(size(latGeoplot));

    % Se muestra sólo una etiqueta cada 10 puntos:
    etiquetas(1:10:end) = string(n(1:10:end));

    % Se muestra también la última estimación:
    etiquetas(end) = n(end);

    LLASatelite = eceftolatlonalt(tablaSatATPVD{1,sateliteDecidido}{1}{1,1}{1}.Posiciones(:,:), constante);
    figure('Name', ['Satélite ', num2str(sateliteDecidido), ' - Punto ', num2str(puntoGrid), ' - Grid ', num2str(espaciadoMaximo), 'º']);
    % Se representan las actualizaciones de "u":
    geoplot(latGeoplot(:), lonGeoplot(:), "-ro", LineWidth=1.25, MarkerSize=6, MarkerEdgeColor="black", MarkerFaceColor="red");
    hold on;

    % Se representa el emisor:
    geoplot(emisorLLA(1), emisorLLA(2), "-pentagram", LineWidth=1.25, MarkerSize=16, MarkerEdgeColor="black", MarkerFaceColor="green");

    % Se representa la actualización final de "u":
    geoplot(LLAFinal(1), LLAFinal(2), "-o", LineWidth=1.25, MarkerSize=16, MarkerEdgeColor="m");

    % Se representa la pasada del satélite:
    geoplot(LLASatelite(:,1), LLASatelite(:,2), "-+", LineWidth=1.25, MarkerSize=2.75, MarkerEdgeColor="g");

    % Se añde el texto a la representación:
    text(latGeoplot(:)', lonGeoplot(:)', etiquetas(:)', "Color", "black", "HorizontalAlignment", "center", "VerticalAlignment", "top", "FontWeight", "bold");
    text(emisorLLA(1), emisorLLA(2), "Emisor", "Color", "black", "HorizontalAlignment", "center", "VerticalAlignment", "bottom", "FontWeight", "bold");
    text(LLAFinal(1), LLAFinal(2), "Final", "Color", "black", "HorizontalAlignment", "center", "VerticalAlignment", "top", "FontWeight", "bold");

    % Se carga un mapa base de satélite:
    geobasemap satellite;

    title("Satélite " + sateliteDecidido + " - Punto " + puntoGrid + " - Grid " + espaciadoMaximo + "º");
    hold off;

end