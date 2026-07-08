%==========================================================================
%
% Función background:
%
% Establece el fondo de la gráfica para dibujar la Tierra en 3D
%
%   background(spec, imagen_via_lactea)
%
% Ver también planet3D.
%
% Copyright © 2021 Tamas Kis
% Última modificación: 2023-05-20
% Website: https://tamaskis.github.io
% Contacto: tamas.a.kis@outlook.com
%--------------------------------------------------------------------------
% Modificado por Pablo Santos Anguix, eliminando elementos no necesarios
% para el FDOA.
%--------------------------------------------------------------------------
% Technical Documentation:
% https://tamaskis.github.io/files/Visualizing_Celestial_Bodies_in_3D.pdf
%--------------------------------------------------------------------------
% ------
% INPUT:
% ------
%   spec              - (char array) 'Negro' o 'Via Lactea'
%   imagen_via_lactea - Imagen de la Vía Láctea cargada previamente
% -----
% NOTA:
% -----
%   • La llamada a la función "background" debe ocurrir ANTES de la llamada
%     a la función "planet3D".
%
%==========================================================================

function background(spec, imagen_via_lactea)
    
    % Fondo de imagen:
    if (~strcmpi(spec,'Negro'))
        
        % Ejes para el fondo:
        axis;
        
        % Renderiza el fondo:
        imshow(imagen_via_lactea);
        
        % Inicia un nuevo objeto de ejes en el que 
        % se puede representar el planeta:
        axes;
        
        % Desactiva los ejes de coordenadas:
        axis off;
        
    % Fondo negro:
    elseif strcmpi(spec,'Negro')
        axis;
        set(gca,'color','k');
    end
    
end