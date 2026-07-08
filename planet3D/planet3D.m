%==========================================================================
%
% Función planet3D:
%
% Función que crea representaciones de alta resolución de la 
% Tierra para aplicaciones de mecánica espacial.
%
%   planet3D(imagen_tierra, constante)
%   planet3D(imagen_tierra, constante, opts)
%   planet_surface = planet3D(__)
%
% Ver también background.
%--------------------------------------------------------------------------
% Copyright © 2021 Tamas Kis
% Última modificación: 2023-05-20
% Website: https://tamaskis.github.io
% Contacto: tamas.a.kis@outlook.com
%--------------------------------------------------------------------------
% Modificado por Pablo Santos Anguix, eliminando elementos no necesarios
% para el FDOA.
%--------------------------------------------------------------------------
% Documentación técnica:
% https://tamaskis.github.io/files/Visualizing_Celestial_Bodies_in_3D.pdf
%--------------------------------------------------------------------------
% ------
% INPUT:
% ------
%   imagen_tierra   - Imagen de la Tierra cargada previamente
%   constante       - Constantes para el cálculo del elipsoide
%   opts            - (OPCIONAL) (1×1 struct) opciones de trazado
%       • Clipping  - (char array) 'on' u 'off' (Por defecto 'off')
%                       • Si 'on', la superficie se "recortará" para 
%                         ajustarse a los ejes al hacer zoom
%       • FaceAlpha - (1×1 double) 0 para un 100% de transparencia, 
%                     1 para 100% de opacidad
%       • Animacion - (1×1 UIAxes) definir para una uifigure, 
%                     animación de órbitas
%
% -------
% OUTPUT:
% -------
%   superficie_tierra  - (1×1 Surface) objeto de superficie que define la Tierra
% -----
% NOTA:
% -----
%   • No es necesario definir todos los campos de "opts"; cuando un campo 
%     se deja sin definir, el resto de las configuraciones del gráfico se 
%     establecen en los valores predeterminados.
%   • Utilice la función "background" para configurar el fondo del gráfico. 
%     Al usar "background" para configurar el fondo del gráfico, la llamada
%     a la función "background" debe ocurrir ANTES de la llamada a la función 
%     "planet3D"; de lo contrario, el fondo se trazará sobre el cuerpo celeste.
%   • Si desea generar gráficos separados en figuras distintas utilizando 
%     la función "planet3D", utilice siempre el comando "drawnow" antes de 
%     inicializar una nueva figura para garantizar que se dibujen los 
%     gráficos correctos en las figuras correctas.
%
%==========================================================================

function superficie_tierra = planet3D(imagenTierra, constante, opts)

    % ------------------------------------
    % Establece (o establece por defecto) opciones de trazado.
    % ------------------------------------

    % Establece transparencia:
    if (nargin < 3) || ~isfield(opts,'FaceAlpha')
        FaceAlpha = 1;
    else
        FaceAlpha = opts.FaceAlpha;
    end

    % Establece el clipping (Por defecto en 'off'):
    if (nargin < 3) || ~isfield(opts,'Clipping')
        Clipping = 'off';
    else
        Clipping = opts.Clipping;
    end
    
    % -------------------------------
    % Geometría del cuerpo celeste.
    % -------------------------------

    if (nargin >= 3) && isfield(opts,'Animacion')
        Axes = opts.Animacion;
        % Obtención de las coordenadas del elipsoide centrado en (0,0,0)
        % utilizando 400 "faces":
        [x,y,z] = ellipsoid(0,0,0,constante.SemiejeMayor,constante.SemiejeMayor,constante.SemiejeMenor,400);
        
        % ------------------------------------------------------------
        % Definición de superficies/coordenadas necesarias para dibujar la Tierra.
        % ------------------------------------------------------------

        % Dibujar la Tierra:
        superficie_tierra = surface(Axes,x,y,z,'FaceColor','texture',...
            'EdgeColor','none','CData',flipud(imagenTierra),'DiffuseStrength',...
            1,'SpecularStrength',0,'FaceAlpha',FaceAlpha);
       
        % ----------------------
        % Formato básico de la gráfica.
        % ----------------------
        
        % Establecer el recorte de los ejes:
        Axes.Clipping = Clipping;
        axis(Axes,'equal')
        view(Axes,3)
    else
        % Obtención de las coordenadas del elipsoide centrado en (0,0,0) 
        % utilizando 400 "faces":
        [x,y,z] = ellipsoid(0,0,0,constante.SemiejeMayor,constante.SemiejeMayor,constante.SemiejeMenor,400);
        
        % ------------------------------------------------------------
        % Definición de superficies/coordenadas necesarias para dibujar la Tierra.
        % ------------------------------------------------------------

        % Dibujar la Tierra:
        superficie_tierra = surface(x,y,z,'FaceColor','texture',...
            'EdgeColor','none','CData',flipud(imagenTierra),'DiffuseStrength',...
            1,'SpecularStrength',0,'FaceAlpha',FaceAlpha);
       
        % ----------------------
        % Formato básico de la gráfica.
        % ----------------------
        
        % Establecer el recorte de los ejes:
        Axes = gca;
        Axes.Clipping = Clipping;
        
        % Longitudes de unidad de datos iguales en cada eje:
        axis equal;
        
        % Vista en 3D:
        view(3);
    end

end