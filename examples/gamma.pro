; Plots model SEDs to understand the effect the variation of different
; parameters.

; Want to create a postscript output file? 1-yes, 0-no
ps=1  ; *CHANGE*
output='gamma.eps' ; output filename     *CHANGE*

; Set output file
if (ps eq 1) then begin
   set_plot, 'ps'
   device,/encapsulated,filename=output
endif else begin
   set_plot, 'X'
endelse

; Uses astro routine plotsym to define filled circles
plotsym, 0, 0.4, /fill

; Defines aspect ratio, look for aspect.pro in Google
; http://www.dfanning.com/tips/ps_aspect.html
;plotPosition = ASPECT(1.)

; Plot log(nu) vs. log(nu L_nu)
readcol,'jet_gamma01.dat',anu,anulum
plot, anu, anulum, xrange=[8,20],yrange=[35,44], xstyle=1+8, ystyle=1, xtitle="log(!7m!3 / Hz)", ytitle="log(!7m!3L!7!dm!n!3 / erg s!u-1!n)", linestyle=0

readcol,'jet_gamma02.dat', anu,anulum
oplot, anu, anulum, linestyle=1

readcol,'jet_gamma03.dat',anu,anulum
oplot, anu, anulum, linestyle=2

;readcol,'jet_gamma04.dat',anu,anulum
;oplot, anu, anulum, linestyle=5




; Additional axis with common units of frequency
axis, xaxis=1, xstyle=1, xticks=12, xtickv=[9.477,10.477,11.477,12.477,13.477,14.477,15.4768,16.383,17.383,18.383, 19.383], xtickname=['10cm','1cm','1mm','100!7l!3m','10!7l!3m','1!7l!3m','1000'+STRING("305B)+'  ','0.1keV','1keV','10keV','100keV']

; Box with description of different lines
legend, ['2.3','4','7'], lines =[0,1,2]

if (ps eq 1) then device,/close
set_plot, 'X'

end
