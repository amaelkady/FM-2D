function write_BeamSpring_CBF (INP)

% Only IMK beams use expected yield stress. Keep the runtime Tcl fy for
% stress-dependent regressions and the existing 1.06/1.17 calibration in Tcl.
global MainDirectory
load(strcat(MainDirectory,'\temp_unpacked'),'NStory','NBay', 'WBay','Splice', 'FrameType','BraceLayout','MF_COLUMNS','MF_BEAMS','MGP_W','MFconnectionOdd','MFconnectionEven','fy','Ry_beam','Units');

fprintf(INP,'###################################################################################################\n');
fprintf(INP,'#                                           MF BEAM SPRINGS                                       #\n');
fprintf(INP,'###################################################################################################\n');
fprintf(INP,'\n');

if MFconnectionOdd==2
    fprintf(INP,'# COMMAND SYNTAX \n');
    fprintf(INP,'# Spring_Connection_ShearTab $SpringID $iNode $jNode $EffectivePlasticStrength $gap $CompositeFlag\n');
    fprintf(INP,'\n');
    fprintf(INP,'set gap 0.08;\n');
end

if FrameType==2
    for Floor=NStory+1:-1:2
        Story=Floor-1;
        if mod(Floor,2)==0 || BraceLayout==2
            for Axis=1:NBay+1

                Bay=max(1,Axis-1);
                Axisi=Bay; Axisj=Bay+1;
                
                Section=MF_BEAMS{Floor-1,Bay};
                [SecDataB,idx]=load_SecData(Section,Units);

                Section=MF_COLUMNS{get_PZ_Column_Row(Floor,NStory,Splice),Axisi};
                [SecDataC,idxCi]=load_SecData(Section,Units);
                
                H_BEAM =  WBay(Bay)*0.5 - 0.5*SecDataC.d(idxCi) - MGP_W(Story,1)*0.5;
                L_BEAM = (WBay(Bay)*0.5 - 0.5*SecDataC.d(idxCi) - MGP_W(Story,1)*0.5)*0.5;
                Lb_BEAM = H_BEAM*0.5;
                My=1.1*SecDataB.Zx(idx)*fy;
                MyIMK=SecDataB.Zx(idx)*fy*Ry_beam;
                
                SpringID02=900000+Floor*1000+Axis*100+02;
                SpringID04=900000+Floor*1000+Axis*100+04;
                
                if MFconnectionEven==1

                    if Axis~=1 && Axis~=NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID02,iNode,jNode);
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID04,iNode,jNode);
                    elseif Axis==1
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID04,iNode,jNode);
                    elseif Axis==NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID02,iNode,jNode);
                    end

                elseif MFconnectionEven==2

                    if Axis~=1 && Axis~=NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID02,iNode,jNode,My);
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID04,iNode,jNode,My);
                    elseif Axis==1
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID04,iNode,jNode,My);
                    elseif Axis==NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID02,iNode,jNode,My);
                    end

                elseif MFconnectionEven==3

                    ConnectionType=2; % Fully Restrained Connection (OTHER-THAN-RBS)
                    if Axis~=1 && Axis~=NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f]  %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID02,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f]  %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID04,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                    elseif Axis==1
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f]  %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID04,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                    elseif Axis==NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f]  %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID02,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                    end
                end
            end
            
            for Bay=1:NBay
                ConnectionType=2;
                Axisi=Bay; Axisj=Bay+1;
                
                Section=MF_BEAMS{Floor-1,Bay};
                [SecDataB,idx]=load_SecData(Section,Units);

                Section=MF_COLUMNS{get_PZ_Column_Row(Floor,NStory,Splice),Axisi};
                [SecDataC,idxCi]=load_SecData(Section,Units);

                H_BEAM =  WBay(Bay)*0.5 - 0.5*SecDataC.d(idxCi) - MGP_W(Story,1)*0.5;
                L_BEAM = (WBay(Bay)*0.5 - 0.5*SecDataC.d(idxCi) - MGP_W(Story,1)*0.5)*0.5;
                Lb_BEAM = H_BEAM*0.5;
                MyIMK=SecDataB.Zx(idx)*fy*Ry_beam;
                
                jNode = 200000+1000*Floor+100*Bay+2;
                iNode = 200000+1000*Floor+100*Bay+12;
                SpringID=900000+Floor*1000+Bay*100+22;
                fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f] %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                
                iNode = 200000+1000*Floor+100*Bay+5;
                jNode = 200000+1000*Floor+100*Bay+15;
                SpringID=900000+Floor*1000+Bay*100+55;
                fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f] %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
            end
            fprintf(INP,'\n');
        end
    end
    fprintf(INP,'\n');
    
    for Floor=NStory+1:-1:2
        Story=Floor-1;
        if mod(Floor,2)~=0 && BraceLayout==1
            for Axis=1:NBay+1
                
                Bay=max(1,Axis-1);
                Axisi=Bay; Axisj=Bay+1;
                
                Section=MF_BEAMS{Floor-1,Bay};
                [SecDataB,idx]=load_SecData(Section,Units);
                
                Section=MF_COLUMNS{get_PZ_Column_Row(Floor,NStory,Splice),Axisi};
                [SecDataCi,idxCi]=load_SecData(Section,Units);
                
                Section=MF_COLUMNS{get_PZ_Column_Row(Floor,NStory,Splice),Axisj};
                [SecDataCj,idxCj]=load_SecData(Section,Units);
                
                H_BEAM =  WBay(Bay) - 0.5*SecDataCi.d(idxCi) - 0.5*SecDataCj.d(idxCj);
                L_BEAM = (WBay(Bay) - 0.5*SecDataCi.d(idxCi) - 0.5*SecDataCj.d(idxCj))*0.5;
                Lb_BEAM = H_BEAM*0.5;
                My=1.1*SecDataB.Zx(idx)*fy;
                MyIMK=SecDataB.Zx(idx)*fy*Ry_beam;
                
                SpringID02=900000+Floor*1000+Axis*100+02;
                SpringID04=900000+Floor*1000+Axis*100+04;
                
                if MFconnectionOdd==1

                    if Axis~=1 && Axis~=NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID02,iNode,jNode);
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID04,iNode,jNode);
                    elseif Axis==1
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID04,iNode,jNode);
                    elseif Axis==NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID02,iNode,jNode);
                    end

                elseif MFconnectionOdd==2

                    if Axis~=1 && Axis~=NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID02,iNode,jNode,My);
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID04,iNode,jNode,My);
                    elseif Axis==1
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID04,iNode,jNode,My);
                    elseif Axis==NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID02,iNode,jNode,My);
                    end

                elseif MFconnectionOdd==3
                    
                    ConnectionType=2; % Fully Restrained Connection (OTHER-THAN-RBS)
                    if Axis~=1 && Axis~=NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f] %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID02,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f] %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID04,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                    elseif Axis==1
                        iNode = 400000+1000*Floor+100*Axis+04;
                        jNode = 100*Floor+10*Axis+04;
                        fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f] %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID04,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                    elseif Axis==NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f] %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID02,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                    end

                end
            end
            fprintf(INP,'\n');
        end
    end
    fprintf(INP,'\n');
end






if FrameType==3
    for Floor=NStory+1:-1:2
        Story=Floor-1;
        for Axis=1:NBay+1

            Bay=max(1,Axis-1);
            Axisi=Bay; Axisj=Bay+1;
            
            Section=MF_BEAMS{Floor-1,Bay};
            [SecDataB,idx]=load_SecData(Section,Units);
            
            Section=MF_COLUMNS{get_PZ_Column_Row(Floor,NStory,Splice),Axisi};
            [SecDataC,idxCi]=load_SecData(Section,Units);
            
            H_BEAM =  WBay(Bay)*0.5 - 0.5*SecDataC.d(idxCi) - MGP_W(Story,1)*0.5;
            L_BEAM = (WBay(Bay)*0.5 - 0.5*SecDataC.d(idxCi) - MGP_W(Story,1)*0.5)*0.5;
            Lb_BEAM = H_BEAM*0.5;
            My=1.1*SecDataB.Zx(idx)*fy;
            MyIMK=SecDataB.Zx(idx)*fy*Ry_beam;
            
            SpringID02=900000+Floor*1000+Axis*100+02;
            SpringID04=900000+Floor*1000+Axis*100+04;
            
            if MFconnectionEven==1
                if Axis~=1 && Axis~=NBay+1
                    if BraceLayout==1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID02,iNode,jNode);
                    end
                    iNode = 400000+1000*Floor+100*Axis+04;
                    jNode = 100*Floor+10*Axis+04;
                    fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID04,iNode,jNode);
                elseif Axis==1
                    iNode = 400000+1000*Floor+100*Axis+04;
                    jNode = 100*Floor+10*Axis+04;
                    fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID04,iNode,jNode);
                elseif BraceLayout==1
                    if Axis==NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Zero  %d  %d %d; ', SpringID02,iNode,jNode);
                    end
                end

            elseif MFconnectionEven==2

                if Axis~=1 && Axis~=NBay+1
                    if BraceLayout==1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID02,iNode,jNode,My);
                    end
                    iNode = 400000+1000*Floor+100*Axis+04;
                    jNode = 100*Floor+10*Axis+04;
                    fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID04,iNode,jNode,My);
                elseif Axis==1
                    iNode = 400000+1000*Floor+100*Axis+04;
                    jNode = 100*Floor+10*Axis+04;
                    fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID04,iNode,jNode,My);
                elseif BraceLayout==1
                    if Axis==NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_ShearTab  %d  %d %d %.4f $gap $Composite; ', SpringID02,iNode,jNode,My);
                    end
                end

            elseif MFconnectionEven==3

                ConnectionType=2;
                if Axis~=1 && Axis~=NBay+1
                    if BraceLayout==1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f]  %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID02,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                    end
                    iNode = 400000+1000*Floor+100*Axis+04;
                    jNode = 100*Floor+10*Axis+04;
                    fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f]  %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID04,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                elseif Axis==1
                    iNode = 400000+1000*Floor+100*Axis+04;
                    jNode = 100*Floor+10*Axis+04;
                    fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f]  %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID04,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                elseif BraceLayout==1
                    if Axis==NBay+1
                        iNode = 100*Floor+10*Axis+02;
                        jNode = 400000+1000*Floor+100*Axis+02;
                        fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f]  %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID02,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
                    end
                end

            end
        end
        
        for Bay=1:NBay
            ConnectionType=2;
            Axisi=Bay; Axisj=Bay+1;
            
            Section=MF_BEAMS{Floor-1,Bay};
            [SecDataB,idx]=load_SecData(Section,Units);
            
            Section=MF_COLUMNS{get_PZ_Column_Row(Floor,NStory,Splice),Axisi};
            [SecDataC,idxCi]=load_SecData(Section,Units);
            
            H_BEAM =  WBay(Bay)*0.5 - 0.5*SecDataC.d(idxCi) - MGP_W(Story,1)*0.5;
            L_BEAM = (WBay(Bay)*0.5 - 0.5*SecDataC.d(idxCi) - MGP_W(Story,1)*0.5)*0.5;
            Lb_BEAM = H_BEAM*0.5;
            MyIMK=SecDataB.Zx(idx)*fy*Ry_beam;
            
            jNode = 200000+1000*Floor+100*Bay+2;
            iNode = 200000+1000*Floor+100*Bay+12;
            SpringID=900000+Floor*1000+Bay*100+22;
            fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f] %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
            
            if BraceLayout==1
                iNode = 200000+1000*Floor+100*Bay+5;
                jNode = 200000+1000*Floor+100*Bay+15;
                SpringID=900000+Floor*1000+Bay*100+55;
                fprintf(INP,'Spring_Connection_FullyRigid %d %d %d $E [expr {$fy * %.12g}] [expr $Comp_I*%.4f] %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f $Composite %d %d; ',SpringID,iNode,jNode,Ry_beam,SecDataB.Ix(idx), SecDataB.d(idx), SecDataB.h_tw(idx), SecDataB.bf_tf(idx), SecDataB.ry(idx), H_BEAM, L_BEAM, Lb_BEAM, MyIMK, ConnectionType, Units);
            end
        end
        fprintf(INP,'\n');
    end
    
    fprintf(INP,'\n');
end