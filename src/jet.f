
c this code calculates the emission from a jet. The references are: 1) Spada et al.
c MNRAS for the physics scenario; 2) Piran (1999) Physics Report for 
c the internal shock equations

	IMPLICIT REAL*8(A-H,O-Z)
	dimension z(0:200),rho(200),gamin(200),gamamax(200),densh(200),
     $		bth(200),b(200),gamac(200),nu(200),nnu(200),nub(200),nuc(200),
     $		numin(200),nulu(200),tau(200),flux(200),npl0(200),nth(200)
     $		,x0(20),y0(20)

	double precision m,mui,mue,mp,npl,npl0,nu,nnu,nth,nub,nuc
	double precision numin,jpl1,jpl2,jpl,jth,nulu,mgam1,mbsl4


	open(23,file='jet1-2.dat')

c *** black hole mass in solar masses? IN
	read(*,*) m
	m=m*1d6
C	m=10.**8.93

	pc=3.086d+18
c	distance=5.3d3*pc

	mp=1.67d-24
	mui=1.24d0
	mue=1.13d0

c *** These are presumably the parameters for the accretion flow.
c *** ion and electron temperatures? IN

	read(*,*) ti
c	ti=10.**11.78d0
	read(*,*) te
c        te=1.d9
	read(*,*) beta
c        beta=0.9d0

	rs=2.*6.672d-8*1.989d33*m/9.d20
	dotme=1.39d18*m
c *** mass-loss rate of the jet - IN
	read(*,*) dotmj
	dotmj=dotmj*dotme
c       dotmj=5.5d-4*dotme
          
	
c now the parameters of the jet: ******************************
c fai: the half angle of the jet; seta: the view angle; gamaj: the Lorentz factor of jet

c *** half-opening angle phi -IN
	read(*,*) fai
	fai=fai/57.3d0
c *** viewing angle - IN
	read(*,*) seta
	seta=seta/57.3d0
c *** Lorentz factor of the jet -IN
	read(*,*) gamaj
c	gamaj=2.3d0
c	gamaj=qrt(1.44d0)
c *** Typical size of the jet-formation region - IN
	read(*,*) z0
	z0=z0*rs

	vj=3.d10*sqrt(1.-1.d0/gamaj/gamaj)
	delta=1./(gamaj-sqrt(gamaj*gamaj-1.d0)*cos(seta))


c *** power-law index of the energy distribution of shock-accelerated
c electrons -IN
	read(*,*) p
c	p=2.23d0
c *** fraction of shock energy in accelerating electrons - IN
	read(*,*) epse
c	epse=0.12d0
c *** energy density of amplified mag. field - IN
	read(*,*) epsb
c	epsb=0.01d0
c *** fraction of electrons that get accelerated in the shock - IN
	read(*,*) xi
c	xi=0.1d0
c *** Lorentz factor of region 2 (the slow shell) to region 1
 	gamash=sqrt(gamaj/2.d0)
	gamash=sqrt((gamaj*gamaj+1.)/2.)
c *** filling factor of the shoch or reconnection sheet
c	f=1.d-0

	switch=1.d0

	do 12 j=1,130
	flux(j)=0.d0
12	continue

	do 11 i=1,100
	z(0)=z0
	z(i)=z0+10.d0**(0.078d0*i)*rs
	rho(i)=dotmj/3.14/z(i)/z(i)/fai/fai/vj

        nth(i)=rho(i)/mp
c nth: the number density of thermal electrons
	densh(i)=(4.*gamash+3.)*rho(i)/mp
c densh is the number density of protons after the shock, 
c i.e., ``n_2'' in notebook

11	continue

	do 10 i=1,100
	
c	te=1.d10/(z(i)/z0)**0.1d0
c	ti=6.d11/(z(i)/z0)**0.1d0
	bth(i)=sqrt(8.*3.14*(1.-beta)/beta*1.38d-16*rho(i)/
     $		mp*(ti/mui+te/mue))
c bth is the B for thermal electrons; the following b is the B for 
c power-law electrons

c the following calculate the jet power

	pjet=dotmj/rho(i)*gamaj*gamaj*(bth(i)*bth(i)/8./3.14+
     $		rho(i)*ti*8.3d7+rho(i)*9.d20)

 	b(i)=sqrt(8.*3.14*epsb*(gamash-1.)*densh(i)*mp)*3.d10

c	print*,'density&B=',i,nth(i),densh(i),bth(i),b(i)
	nub(i)=2.8d+6*b(i)

c nub: the Lamo frequency of electrons in B
	
	gamamax(i)=0.1d0*sqrt(sqrt(1.d4/1.d4))*sqrt(1./4.8d-10/bth(i))*
     $		9.1d-28*9.d20/4.8d-10

c the above is the maximum Lorentz factor of elctrons accelerated by reconnection.
c from Lytikov.

c>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
c now calculate gamin

	if(p.gt.2.01) then
	gamin(i)=(p-2.)/(p-1.)*1838.d0*(gamash-1.)*epse/xi
	else
	gamin(i)=((2.-p)/(p-1.)*1838.d0*(gamash-1.)*epse/xi*gamamax(i)
     $		**(p-2.))**(1./(p-1.))
	endif

	numin(i)=0.45d0*gamin(i)*gamin(i)*nub(i)

c>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
	
	gamac(i)=2.4d19/b(i)/b(i)/z(i)

	if(gamac(i).gt.gamin(i).and.switch.gt.0.) then 
c     	print*,'gamac(i).gt.gamin(i)',i,gamac(i)/gamin(i),gamin(i)
	switch=-1.d0
	endif
	
c	if(gamac(i).gt.gamin(i))
c    $  print*,'gamac(i).gt.gamin(i)',i,gamac(i)/gamin(i),gamin(i)

        if(gamac(i).gt.gamin(i)) then
        f=1.d0
        else
        f=gamac(i)/gamin(i)
        f=1.d-2
        endif

	f=0.1d0
c f above denotes the fraction of collised shells and the turbulent 
c magnetic field after the shock front to the local whole region 'R'.

	npl0(i)=xi*densh(i)*gamin(i)**(p-1.)*f
c nplo above denotes the ``N_pl'' for the injected electrons. note ``f''

c------------------------------------------------
	do 20 j=1,130
c-------------------------------------------------
	nnu(j)=10.d0**(8.1+0.1d0*j)
	nu(j)=nnu(j)/delta

c the emmisivity of thermal electrons

	setae=1.686d-10*te
	setai=9.181d-14*ti
	xx=5.29d-12*nu(j)/setae/setae/sqrt(rho(i)
     $         )/sqrt((1.-beta)/beta)/sqrt(ti/mui+te/mue)
        fxx=4.0505/xx**(1./6.d0)*(1.+0.4d0/xx**0.25d0+
     $          0.5316d0/sqrt(xx))*exp(-1.8899d0*xx**0.33333333333d0)
        fk2=mbsl4(2,1.d0/setae)

        jth=nth(i)*7.68d-30/sqrt(3.)*nu(j)*fxx/fk2

c note here jth above is for per sr.!!!!!!!

c now calculate the black body radiation spectrum

        	if (4.8d-11*nu(j)/te.gt.1.d-4) then
        	bnu=1.47d-47*nu(j)*nu(j)*nu(j)/(exp(4.8d-11*nu(j)/te)-1.d0)
        	else
        	bnu=1.47d-47*nu(j)*nu(j)*nu(j)/(4.8d-11*nu(j)/te)
        	endif

        ath=jth/bnu

c-------------------------------------------------
c Power-law electrons: emission and absorption coefficients: apl & jpl
c-------------------------------------------------
c first, determine the value of 'p'!!!!
c nuc:  the cooling break frequency,
c gamac: the cooling Lorentz factor of electrons

	nuc(i)=0.45d0*gamac(i)*gamac(i)*nub(i)

c***************************************************
	IF(GAMAC(I).LT.GAMIN(I)) THEN		
c***************************************************
	
	if(nu(j).lt.400.*numin(i)) then

	pp=2.01d0
	npl=npl0(i)*(p-1.)*gamac(i)*gamin(i)**(1.-p)
	
	gama1=gamac(i)  
        gama2=gamin(i)

        x1=nu(j)/(1.5*gama1*gama1*nub(i)*0.5d0)
        x2=nu(j)/(1.5*gama2*gama2*nub(i)*0.5d0)

        if(x1.lt.10.) then

	call lagr13(x0,y0,20,x1,y1)
        else
        y1=sqrt(3.1416/2.*exp(-x1)*x1**(-1./6.)
     $          *(1.+43./72./x1-17375./10368./x1/x1))
        y1=y1/210.d0
        endif   

        if(x2.lt.10.) then
        call lagr13(x0,y0,20,x2,y2)
        else
        y2=sqrt(3.1416/2.*exp(-x2)*x2**(-1./6.d0)
     $          *(1.+43./72./x2-17375./10368./x2/x2))
        y2=y2/210.d0
        endif

        hn1=2.*3.14*sqrt(3.14)*mgam1((pp+5.d0)/4.)/mgam1((pp+7.d0)/4.)
        cjp1=0.5*npl*sqrt(3.)/2.*4.8*4.8d-20/3.d10
        jpl1=cjp1*nub(i)*(2.*nu(j)/3./nub(i))**((1.-pp)/2.)*hn1*(y2-y1)

	else
        jpl1=0.d0

        endif

	if(nu(j).gt.numin(i)/400.) then

	pp=p+1.
	npl=npl0(i)*(p-1.)*gamac(i)
	
	gama1=gamin(i)
        gama2=gamamax(i)

        x21=nu(j)/(1.5*gama1*gama1*nub(i)*0.5d0)
        x22=nu(j)/(1.5*gama2*gama2*nub(i)*0.5d0)

        if(x21.lt.10.) then
        call lagr13(x0,y0,20,x21,y21)
        else
        y21=sqrt(3.1416/2.*exp(-x21)*x21**(-1./6.)
     $          *(1.+43./72./x21-17375./10368./x21/x21))
        y21=y21/210.d0
        endif

	
        if(x22.lt.10.) then
        call lagr13(x0,y0,20,x22,y22)
        else
        y22=sqrt(3.1416/2.*exp(-x22)*x22**(-1./6.d0)
     $          *(1.+43./72./x22-17375./10368./x22/x22))
        y22=y22/210.d0
        endif

        hn2=2.*3.14*sqrt(3.14)*mgam1((pp+5.d0)/4.)/mgam1((pp+7.d0)/4.)
        cjp2=0.5*npl*sqrt(3.)/2.*4.8*4.8d-20/3.d10
        jpl2=cjp2*nub(i)*(2.*nu(j)/3./nub(i))**((1.-pp)/2.)
     $		*hn2*(y22-y21)

        else
        jpl2=0.d0
        endif

        jpl=(jpl1+jpl2)/4./3.1416

c now calculate the number density at different frequency. This is to calculate the absorp.

        if(nu(j).lt.numin(i)) then
        pp=2.01
        npl=npl0(i)*(p-1.)*gamac(i)*gamin(i)**(1.-p)
        else
        pp=p+1.
        npl=npl0(i)*(p-1.)*gamac(i)
        endif

c******************************************
        ELSE
c********************************************

	if(nu(j).lt.200.*nuc(i)) then

        pp=p
        npl=npl0(i)*(p-1.)

        gama1=gamin(i)
        gama2=gamac(i)

        x1=nu(j)/(1.5*gama1*gama1*nub(i)*0.5d0)
        x2=nu(j)/(1.5*gama2*gama2*nub(i)*0.5d0)

        if(x1.lt.10.) then
        call lagr13(x0,y0,20,x1,y1)
        else
        y1=sqrt(3.1416/2.*exp(-x1)*x1**(-1./6.)
     $          *(1.+43./72./x1-17375./10368./x1/x1))
        y1=y1/110.d0
        endif

        if(x2.lt.10.) then
        call lagr13(x0,y0,20,x2,y2)
        else
        y2=sqrt(3.1416/2.*exp(-x2)*x2**(-1./6.d0)
     $          *(1.+43./72./x2-17375./10368./x2/x2))
        y2=y2/110.d0
        endif

        hn1=2.*3.14*sqrt(3.14)*mgam1((pp+5.d0)/4.)/mgam1((pp+7.d0)/4.)
        cjp1=0.5*npl*sqrt(3.)/2.*4.8*4.8d-20/3.d10
        jpl1=cjp1*nub(i)*(2.*nu(j)/3./nub(i))**((1.-pp)/2.)*hn1*(y2-y1)

        else
        jpl1=0.d0

        endif

        if(nu(j).gt.nuc(i)/200.) then

        pp=p+1.d0
        npl=npl0(i)*(p-1.)*gamac(i)

        gama1=gamac(i)
        gama2=gamamax(i)

        x21=nu(j)/(1.5*gama1*gama1*nub(i)*0.5d0)
        x22=nu(j)/(1.5*gama2*gama2*nub(i)*0.5d0)

        if(x21.lt.10.) then
        call lagr13(x0,y0,20,x21,y21)
        else
        y21=sqrt(3.1416/2.*exp(-x21)*x21**(-1./6.)
     $          *(1.+43./72./x21-17375./10368./x21/x21))
        y21=y21/110.d0
        endif

	if(x22.lt.10.) then
        call lagr13(x0,y0,20,x22,y22)
        else
        y22=sqrt(3.1416/2.*exp(-x22)*x22**(-1./6.d0)
     $          *(1.+43./72./x22-17375./10368./x22/x22))
        y22=y22/110.d0
        endif

        hn2=2.*3.1416*sqrt(3.14)*mgam1((pp+5.)/4.)/mgam1((pp+7.)/4.)
        cjp2=0.5*npl*sqrt(3.)/2.*4.8*4.8d-20/3.d10
        jpl2=cjp2*nub(i)*(2.*nu(j)/3./nub(i))**((1.-pp)/2.)
     $		*hn2*(y22-y21)

        else
        jpl2=0.d0
        endif

        jpl=(jpl1+jpl2)/4./3.1416

c now calculate the number density at different frequency. This is to calculate the absorp.

        if(nu(j).lt.nuc(i)) then
        pp=p
        npl=npl0(i)*(p-1.)
        else
        pp=p+1.
        npl=npl0(i)*(p-1.)*gamac(i)
        endif

	
c****************************************************
	ENDIF
c***************************************************


	capl=sqrt(3.*3.1416)/8.*3.**(pp/2.)*(pp-1.)/9.1d-28
     $      *mgam1((3.d0*pp+2.)/12.)*mgam1((3.d0*pp+22.)/12.)
     $      *mgam1((6.d0+pp)/4.)/mgam1((8.d0+pp)/4.)
        apl=capl*7.68d-30*npl*(nub(i)/nu(j))**((pp+4.)/2.)/nu(j)

        source=((1.-xi)*jth*1.d0+1.*jpl)/(1.d0*ath+1.*apl)

        tau(j)=(1.*apl+1.d0*ath)*z(i)*fai/sin(seta)/1.d0
        
	area=2.d0*(z(i)*fai)*(z(i)-z(i-1))

	if(tau(j).gt.1.d-3) then
	flux(j)=area*source*(1.-dexp(-tau(j)))+flux(j)
	else
	flux(j)=flux(j)+area*source*tau(j)
	endif
	
	nulu(j)=nu(j)*flux(j)*delta**3.d0

20	continue
10	continue

	do 31 kk=1,130

        write(23,50) log10(nnu(kk)),log10(nulu(kk))
31      continue

50      format(2e15.6)

c ***
	print*,'Jet power =',pjet

        end

	

	function mgam1(x)
	implicit real*8(a-h,o-z)
        double precision mgam1,x,y,t,s,u,a(11)
        data a/0.0000677106,-0.0003442342,0.0015397681,
     $  -0.0024467480,0.0109736958,-0.0002109075,
     $  0.0742379071,0.0815782188,0.4118402518,0.422784337,1.0/
        if (x.le.0.) then
        write(*,*) 'ERR ** x< 0!'
        mgam1=-1.0
        return
        endif
        y=x
        if (y.le.1.0) then
        t=1.0/(y*(y+1.0))
        y=y+2.0
        else if (y.le.2.0) then
        t=1.0/y
        y=y+1.0
        else if (y.le.3.) then
        t=1.0
        else
        t=1.0   
10      if(y.gt.3.) then
        y=y-1.0
        t=t*y   
        goto 10
        endif
        endif
        s=a(1)  
        u=y-2.0
        do 20 i=1,10
20      s=s*u+a(i+1)
        s=s*t
        mgam1=s
        return
        end


	
	function mbsl4(n,x)
	implicit real*8(a-h,o-z)
        double precision mbsl4,x,mbsl3
        double precision y,p,b0,b1,a(7),b(7),c(7),d(7)
        data a/-0.57721566,0.4227842,0.23069756,0.0348859,
     $          0.00262698,0.0001075,0.0000074/
        data b/1.0,0.15443144,-0.67278579,-0.18156897,
     $          -0.01919402,-0.00110404,-0.00004686/
        data c/1.25331414,-0.07832358,0.02189568,-0.01062446,
     $          0.00587872,-0.0025154,0.00053208/
        data d/1.25331414,0.23498619,-0.0365562,0.01504268,
     $          -0.00780353,0.00325614,-0.00068245/
        if(n.lt.0) n=-n
        if(x.lt.0.) x=-x
        if(x+1.0.eq.1.) then
        mbsl4=1.d+35
        return
        endif
        if(n.ne.1) then
        if(x.le.2.) then
        y=x*x/4.
        p=a(7)
        do 10 i=6,1,-1
 10      p=p*y+a(i)
        p=p-mbsl3(0,x)*log(x/2.)
        else
        y=2.0/x
        p=c(7)
        do 20 i=6,1,-1
 20     p=p*y+c(i)
        p=p*exp(-x)/sqrt(x)
        endif
        endif
        if(n.eq.0) then
        mbsl4=p
        return
        endif
        b0=p
        if(x.le.2.0) then
        y=x*x/4.
        p=b(7)
        do 30 i=6,1,-1
 30     p=p*y+b(i)
        p=p/x+mbsl3(1,x)*log(x/2.)
        else
        y=2./x
        p=d(7)
        do 40 i=6,1,-1
 40     p=p*y+d(i)
	p=p*exp(-x)/sqrt(x)
        endif
        if(n.eq.1) then
        mbsl4=p
        return
        endif
        b1=p
        y=2./x
        do 50 i=1,n-1
        p=b0+i*y*b1
        b0=b1
        b1=p
 50     continue
        mbsl4=p
        return
        end
C THIS PROGRAM IS TO CALCULATE THE MODIFIED BASEL FUNCTION OF THE FIRST KIND
C IT IS CORRECT!!!!!!!!!!!!!!!
	function mbsl3(n,x)
	implicit real*8(a-h,o-z)
        double precision mbsl3,x
        double precision t,y,p,b0,b1,q,a(7),b(7),c(9),d(9)
        data a/1.0, 3.5156229,3.0899424,1.2067492,
     $          0.2659732,0.0360768,0.0045813/
        data b/0.5,0.87890594,0.51498869,0.15084934,0.02658773,
     $          0.00301532,0.00032411/
        data c/0.39894228,0.01328592,0.00225319,-0.00157565,
     $          0.00916281,-0.02057706,0.02635537,
     $          -0.01647663,0.00392377/
        data d/0.39894228,-0.03988024,-0.00362018,0.00163801,
     $       -0.01031555,0.02282967,-0.02895312,0.01787654,-0.00420059/

        if(n.lt.0) n=-n
        t=abs(x)
        if (n.ne.1) then
         if(t.lt.3.75) then
           y=(x/3.75)*(x/3.75)
           p=a(7)
           do 10 i=6,1,-1
  10       p=p*y+a(i)
         else
           y=3.75/t
           p=c(9)
           do 20 i=8,1,-1
 20        p=p*y+c(i)
           p=p*exp(t)/sqrt(t)
         endif
        endif
        if(n.eq.0) then
         mbsl3=p
        return
        endif
        q=p
        if(t.lt.3.75) then
        y=(x/3.75)**2.d0
        p=b(7)
        do 30 i=6,1,-1
 30     p=p*y+b(i)
        p=p*t
        else
        y=3.75/t
        p=d(9)
        do 40 i=8,1,-1
 40     p=p*y+d(i)
	p=p*exp(t)/sqrt(t)
        endif
        if(x.lt.0.0) p=-p
        if(n.eq.1) then
        mbsl3=p
        return
        endif
        if(x+1.0.eq.1.0) then
        mbsl3=0.0
        return
        endif
        y=2.0/t
        t=0.0
        b1=1.0
        b0=0.0
        m=sqrt(40.0*n)
        m=m+n
        m=m+m
        do 50 i=m,1,-1
        p=b0+i*y*b1
        b0=b1
        b1=p
        if(abs(b1).gt.1.d+10) then
        t=t*1.d-10
        b0=b0*1.d-10
        b1=b1*1.d-10
        endif
        if(i.eq.n) t=b0
 50     continue
        p=t*q/b1
        if((x.lt.0.0).and.(mod(n,2).eq.1)) p=-p
        mbsl3=p
        return
        end


	subroutine lagr13(x0,y0,n,x,y)
        implicit real*8(a-h,o-z)
        dimension x0(n),y0(n)
        x0(1)=0.d0
        y0(1)=2.531d0
        x0(2)=0.2d0
        y0(2)=1.585d0
        x0(3)=0.4d0
        y0(3)=1.170d0
        x0(4)=0.6d0
        y0(4)=0.891d0
        x0(5)=0.8d0
        y0(5)=0.690d0
        x0(6)=1.0d0
        y0(6)=0.537d0   

        x0(7)=1.2d0
        y0(7)=0.425d0
        x0(8)=1.4d0
        y0(8)=0.338d0
        x0(9)=1.6d0
        y0(9)=0.271d0
        x0(10)=1.8d0
        y0(10)=0.215d0
        x0(11)=2.0d0
        y0(11)=0.172d0
        x0(12)=2.5d0
        y0(12)=0.097d0
        x0(13)=3.0d0
        y0(13)=0.056d0
        x0(14)=4.0d0
        y0(14)=0.019d0
        x0(15)=5.0d0
        y0(15)=0.0068d0
        x0(16)=6.0d0
        y0(16)=0.0024d0
        x0(17)=7.0d0
        y0(17)=0.00087d0
        x0(18)=8.0d0
        y0(18)=0.00031d0
        x0(19)=9.0d0
        y0(19)=0.000112d0
        x0(20)=10.d0
        y0(20)=0.000040d0

	i=1
10      if(x.lt.0.5d0*(x0(i+1)+x0(i+2))) goto 30
        if(x.ge.0.5d0*(x0(n-2)+x0(n-1))) goto 20
        i=i+1
        goto 10
20      i=n-2
30      m=i+2
        y=0.d0
        do 60 j=i,m
        p2=1.d0
        do 50 k=i,m
        if(j-k) 40,50,40
40      p2=p2*(x-x0(k))/(x0(j)-x0(k))
50      continue
60      y=y+p2*y0(j)
        return
        end
