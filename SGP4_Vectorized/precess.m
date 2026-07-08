%==========================================================================
%
% Función precess:
%
% Esta función calcula la matriz de transformación que tiene en cuenta los 
% efectos de la precesión. Tanto las teorías de 1980 como las de 2000 
% están contempladas. Nótese que los parámetros requeridos 
% difieren ligeramente.
%
% Autor:                 David Vallado          719-573-2600    25 jun 2002
% Última modificación:   Pablo Santos Anguix
%
% Revisiones:
%   Vallado     - Consolidar con IAU 2000                   14 feb 2005
%
% Inputs          Descripción                        Rango / Unidades
%   ttt         - Siglos julianos de tt              Siglos
%   opt         - Opción de método                   '01', '02', '96', '80'
%
% Outputs:
%   prec        - Matriz de transformación para MOD–J2000   (Solo 80)
%   psia        - Ángulo de precesión canónico       Rad    (Solo 00)
%   wa          - Ángulo de precesión canónico       Rad    (Solo 00)
%   ea          - Ángulo de precesión canónico       Rad    (Solo 00)
%   xa          - Ángulo de precesión canónico       Rad    (Solo 00)
%
% Locales:
%   ttt2        - ttt al cuadrado
%   ttt3        - ttt al cubo
%   zeta        - Ángulo de precesión                Rad
%   z           - Ángulo de precesión                Rad
%   theta       - Ángulo de precesión                Rad
%   oblo        - Valor de la oblicuidad en la época J2000
%
% Referencias:
%   Vallado       2004, 214-216, 219-221
%
% [prec,psia,wa,ea,xa] = precess (ttt, opt);
%
%==========================================================================

function [prec,psia,wa,ea,xa] = precess (ttt, opt)

    % " a Radianes:
    convrt = pi / (180.0*3600.0);
    ttt2= ttt * ttt;
    ttt3= ttt2 * ttt;
    
    % Ángulos de precesión FK4 B1950:
    if strcmp(opt,'50')
    
        % Página 107 del Seidelmann:             
        % Para estas llamadas, ttt vendrá con la fecha juliana actual:
        % t1= 0.0; %(ttt - 2433282.42345905)/365242.198782;  % Establecer el inicio en B1850, 0.0 para simplificar
        % t2= (ttt - 2396758.203)/365242.198782;  % Utiliza B1850
        % ttt = t2 - t1;
        % ttt2 = ttt * ttt;
        % ttt3 = ttt * ttt2;
        % fprintf(1,'50prec %15.9f  \n',ttt);
        % Exp Supp 61 página 38
        % psia = 50.3708 + 0.0050 * ttt;
        % wa = 0.0;
        % ea = 0.0;
        % xa = 0.1247 - 0.0188 * ttt;
        % zeta =  (23035.545 + 139.720*t1 + 0.060 *t1*t1)*ttt + (30.240-0.270*t1)*ttt2 + 17.995*ttt3; % "
        % theta=  (20051.12 - 85.29*t1 - 0.37 *t1*t1)*ttt + (-42.65-0.37*t1)*ttt2 - 41.80*ttt3;
        % z    =  (23035.545 + 139.720*t1 + 0.060 *t1*t1)*ttt + (109.480+0.390*t1)*ttt2 + 18.325*ttt3;
        
        % Método de Newcomb Exp Supp 61, pero véase GTDS pág. 3-17
        % Exp Supp 61 dice usar 1900, pero GTDS dice usar 1950.
        % Para estas llamadas, ttt vendrá con la fecha juliana actual.

        t1= 0.0; %(ttt - 2415020.31352)/36524.2198782;  % Establecer el inicio en B1900, 0.0 para simplificar

        % t2= (ttt - 2415020.31352)/36525;   % Utiliza B1900   
        t2= (ttt - 2433282.42345905)/36525;  % Utiliza B1950  
        % ttt = t2 - t1;
        % ttt2 = ttt * ttt;
        % ttt3 = ttt * ttt2;
        % exp supp 61 pg 38
        psia = 50.3708 + 0.0050 * ttt;
        wa = 0.0; % Not sure which one is which...
        ea = 84428.26 -   46.845*ttt - 0.00059*ttt2 + 0.00181*ttt3;
        xa = 0.1247 - 0.0188 * ttt;
        fprintf(1,'50prec %15.9f  \n',ttt);
        % Parece que Exp Supp 61 acepta 1900 como época, y Seidelmann acepta las medidas indicadas.
        % zeta =  (2304.25 + 1.396*t1)*ttt + 0.302*ttt2 + 0.018*ttt3; % "
        % theta=  (2004.682 - 0.853*t1)*ttt -0.426*ttt2 - 0.042*ttt3;
        % z    =  (2304.25 + 1.396*t1)*ttt + 1.093*ttt2 + 0.018*ttt3;
        % GTDS pág. 3-17 usa días desde 1950, evitando constantes largas de precesión...
        zeta =  2304.9969*ttt + 0.302*ttt2 + 0.01808*ttt3; % "
        theta=  2004.2980*ttt -0.425936*ttt2 - 0.0416*ttt3;
        z    =  2304.9969*ttt + 1.092999*ttt2 + 0.0192*ttt3;
        
        % tp-008 36-45
        % ttt son siglos julianos desde 1950 (36524.22 días):
        prec(1,1) =  1.0 - 2.9696e-4 * ttt2 - 1.3e-7 * ttt3;
        prec(1,2) =  2.234941e-2 * ttt + 6.76e-6 * ttt2 - 2.21e-6 * ttt3;
        prec(1,3) =  9.7169e-3 * ttt - 2.07e-6 * ttt2 - 9.6e-7 * ttt3;
        prec(2,1) =  -prec(1,2);
        prec(2,2) =  1.0 - 2.4975e-4 * ttt2 - 1.5e-7 * ttt3;
        prec(2,3) =  - 1.0858e-4 * ttt2;
        prec(3,1) =  -prec(1,3);
        prec(3,2) =  prec(2,3);
        prec(3,3) =  1.0 - 4.721e-5 * ttt2;
    
        % Devolver estos valores para pruebas:
        psia = zeta;
        wa = theta;
        ea = z;

    % Ángulos de precesión de IAU 76:
    else
        if strcmp(opt,'80')
            % fprintf(1,'80prec %15.9f  \n',ttt);
            psia =             5038.7784*ttt - 1.07259*ttt2 - 0.001147*ttt3; % "
            wa   = 84381.448                 + 0.05127*ttt2 - 0.007726*ttt3;
            ea   = 84381.448 -   46.8150*ttt - 0.00059*ttt2 + 0.001813*ttt3;
            xa   =               10.5526*ttt - 2.38064*ttt2 - 0.001125*ttt3;
            zeta =             2306.2181*ttt + 0.30188*ttt2 + 0.017998*ttt3; % "
            theta=             2004.3109*ttt - 0.42665*ttt2 - 0.041833*ttt3;
            z    =             2306.2181*ttt + 1.09468*ttt2 + 0.018203*ttt3;
        % Ángulos de precesión de IAU 03:
        else
            oblo =  84381.406; % "
            psia =  (((( -0.0000000951 * ttt + 0.000132851 ) * ttt - 0.00114045 ) * ttt - 1.0790069 ) * ttt + 5038.481507 ) * ttt; % "
            wa   =  ((((  0.0000003337 * ttt - 0.000000467 ) * ttt - 0.00772503 ) * ttt + 0.0512623 ) * ttt -    0.025754 ) * ttt + oblo;
            ea   =  (((( -0.0000000434 * ttt - 0.000000576 ) * ttt + 0.00200340 ) * ttt - 0.0001831 ) * ttt -   46.836769 ) * ttt + oblo;
            xa   =  (((( -0.0000000560 * ttt + 0.000170663 ) * ttt - 0.00121197 ) * ttt - 2.3814292 ) * ttt +   10.556403 ) * ttt;
            
            zeta =  (((( - 0.0000003173 * ttt - 0.000005971 ) * ttt + 0.01801828 ) * ttt + 0.2988499 ) * ttt + 2306.083227 ) * ttt + 2.650545; % "
            theta=  (((( - 0.0000001274 * ttt - 0.000007089 ) * ttt - 0.04182264 ) * ttt - 0.4294934 ) * ttt + 2004.191903 ) * ttt;
            z    =  ((((   0.0000002904 * ttt - 0.000028596 ) * ttt + 0.01826837 ) * ttt + 1.0927348 ) * ttt + 2306.077181 ) * ttt - 2.650545;
        end
    end
    
    % Convertir unidades a radianes:
    psia = psia  * convrt; % Radianes
    wa   = wa    * convrt;
    ea   = ea    * convrt;
    xa   = xa    * convrt;
    zeta = zeta  * convrt; 
    theta= theta * convrt;
    z    = z     * convrt;
    
    if (strcmp(opt,'80')==1) % || (strcmp(opt,'50') == 1)
        coszeta  = cos(zeta);
        sinzeta  = sin(zeta);
        costheta = cos(theta);
        sintheta = sin(theta);
        cosz     = cos(z);
        sinz     = sin(z);
        
        % Formar la matriz de MOD a J2000:
        prec(1,1) =  coszeta * costheta * cosz - sinzeta * sinz;
        prec(1,2) =  coszeta * costheta * sinz + sinzeta * cosz;
        prec(1,3) =  coszeta * sintheta;
        prec(2,1) = -sinzeta * costheta * cosz - coszeta * sinz;
        prec(2,2) = -sinzeta * costheta * sinz + coszeta * cosz;
        prec(2,3) = -sinzeta * sintheta;
        prec(3,1) = -sintheta * cosz;
        prec(3,2) = -sintheta * sinz;
        prec(3,3) =  costheta;
        
        % Hacer rotaciones en su lugar:
        % p1 = rot3mat( z );
        % p2 = rot2mat( -theta );
        % p3 = rot3mat( zeta );
        % prec = p3*p2*p1;
    elseif (strcmp(opt,'50') ~= 1)
        oblo = oblo * convrt; % " a Radianes
        a4  = rot3mat(-xa);
        a5  = rot1mat(wa);
        a6  = rot3mat(psia);
        a7  = rot1mat(-oblo);
        prec = a7*a6*a5*a4;
       % prec = zeros(3);
    end

end