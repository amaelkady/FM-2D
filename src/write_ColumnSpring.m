function [Py_Col]=write_ColumnSpring (INP)

global MainDirectory
load(strcat(MainDirectory,'\temp_unpacked'), 'NStory', 'NBay', 'HStory', 'ColElementOption', 'PM_Option', 'MF_COLUMNS', 'MF_BEAMS', 'Splice', 'fy', 'Ry_column', 'Units');

fprintf(INP,'###################################################################################################\n');
fprintf(INP,'#                                           MF COLUMN SPRINGS                                     #\n');
fprintf(INP,'###################################################################################################\n');
fprintf(INP,'\n');

[Pred]=get_Col_Axial_Force(PM_Option);

for Fi=NStory+1:-1:1
    Si=min(NStory,Fi);
    if Fi~=NStory+1 && Fi~=1
        for Axis=1:NBay+1
            Bay=max(1,Axis-1);

            % Bottom end of the column above this floor: the current row is below its splice.
            Section=MF_COLUMNS{Si,Axis};
            SectionC=Section;
            [SecDataC,idx]=load_SecData(Section,Units);

            Section=MF_BEAMS{Fi,Bay};
            [SecDataB1,idxB1]=load_SecData(Section,Units);

            Section=MF_BEAMS{Fi-1,Bay};
            [SecDataB2,idxB2]=load_SecData(Section,Units);

            L_Col  =  HStory(Si) - 0.5*SecDataB1.d(idxB1) - 0.5*SecDataB2.d(idxB2);
            Ls_Col =  L_Col*0.5;
            Lb_Col =  L_Col;

            [My_mod,Py]=columnStrength(SectionC,SecDataC,idx,fy,Ry_column,1);
            Py_Col(Si,Axis)   = Py;
            PgPy = Pred(Si,Axis)/Py;

            iNode = 400000+1000*Fi+100*Axis+03;
            jNode = 100*Fi+10*Axis+03;
            SpringID=900000+Fi*1000+Axis*100+03;

            if ColElementOption==1
                if ~contains(SectionC, 'W')==0
                    fprintf(INP,'Spring_Column_WideFlange %7d %7d %7d $E $fy %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %d; ', SpringID,iNode,jNode,SecDataC.Ix(idx),SecDataC.d(idx), SecDataC.h_tw(idx), SecDataC.bf_tf(idx),SecDataC.ry(idx),L_Col,Ls_Col,Lb_Col,My_mod,PgPy,Units);
                elseif ~contains(SectionC, 'HSS')==0
                    fprintf(INP,'Spring_Column_HSS %7d %7d %7d $E $fy %.4f %.4f %.4f %.4f %.4f; ', SpringID,iNode,jNode,SecDataC.Ix(idx), SecDataC.h_t(idx),L_Col,My_mod,PgPy);
                end
            else
                fprintf(INP,'Spring_Rigid %7d %7d %7d; ', SpringID,iNode,jNode);
            end

        end
        fprintf(INP,'\n');

        for Axis=1:NBay+1
            Bay=max(1,Axis-1);

            % Top end of the column below this floor: use the next row only above a splice.
            Story=Fi-1;
            Section=MF_COLUMNS{Story,Axis};
            if Splice(Story,1)==1; Section=MF_COLUMNS{min(Story+1,NStory),Axis}; end
            SectionC=Section;
            [SecDataC,idx]=load_SecData(Section,Units);

            Section=MF_BEAMS{Story,Bay};
            [SecDataB1,idxB1]=load_SecData(Section,Units);
            L_Col = HStory(Story) - 0.5*SecDataB1.d(idxB1);
            if Story>1
                Section=MF_BEAMS{Story-1,Bay};
                [SecDataB2,idxB2]=load_SecData(Section,Units);
                L_Col = L_Col - 0.5*SecDataB2.d(idxB2);
            end
            Ls_Col  = L_Col*0.5;
            Lb_Col =  L_Col;

            [My_mod,Py]=columnStrength(SectionC,SecDataC,idx,fy,Ry_column,1.1);
            Py_Col(Story,Axis)   = Py;
            PgPy = Pred(Si-1,Axis)/Py;

            iNode = 100*Fi+10*Axis+01;
            jNode = 400000+1000*Fi+100*Axis+01;
            SpringID=900000+Fi*1000+Axis*100+01;

            if ColElementOption==1
                if ~contains(SectionC, 'W')==0
                    fprintf(INP,'Spring_Column_WideFlange %7d %7d %7d $E $fy %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %d; ', SpringID,iNode,jNode,SecDataC.Ix(idx),SecDataC.d(idx), SecDataC.h_tw(idx), SecDataC.bf_tf(idx),SecDataC.ry(idx),L_Col,Ls_Col,Lb_Col,My_mod,PgPy,Units);
                elseif ~contains(SectionC, 'HSS')==0
                    fprintf(INP,'Spring_Column_HSS %7d %7d %7d $E $fy %.4f %.4f %.4f %.4f %.4f; ', SpringID,iNode,jNode,SecDataC.Ix(idx), SecDataC.h_t(idx),L_Col,My_mod,PgPy);
                end
            else
                fprintf(INP,'Spring_Rigid %7d %7d %7d; ', SpringID,iNode,jNode);
            end

        end

    elseif Fi==NStory+1  && NStory~=1

        for Axis=1:NBay+1
            Bay=max(1,Axis-1);

            Section=MF_COLUMNS{Si,Axis};
            SectionC=Section;
            [SecDataC,idx]=load_SecData(Section,Units);

            Section=MF_BEAMS{Fi-1,Bay};
            [SecDataB1,idxB1]=load_SecData(Section,Units);

            Section=MF_BEAMS{Fi-2,Bay};
            [SecDataB2,idxB2]=load_SecData(Section,Units);

            L_Col  = HStory(Si) - 0.5*SecDataB1.d(idxB1) - 0.5*SecDataB2.d(idxB2);
            Ls_Col = L_Col*0.5;
            Lb_Col = L_Col;
            [My_mod,Py]=columnStrength(SectionC,SecDataC,idx,fy,Ry_column,1.1);

            Py_Col(Si,Axis)   = Py;
            PgPy = Pred(Si,Axis)/Py;

            iNode = 100*Fi+10*Axis+01;
            jNode = 400000+1000*Fi+100*Axis+01;
            SpringID=900000+Fi*1000+Axis*100+01;

            if ColElementOption==1
                if ~contains(SectionC, 'W')==0
                    fprintf(INP,'Spring_Column_WideFlange %7d %7d %7d $E $fy %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %d; ', SpringID,iNode,jNode,SecDataC.Ix(idx),SecDataC.d(idx), SecDataC.h_tw(idx), SecDataC.bf_tf(idx),SecDataC.ry(idx),L_Col,Ls_Col,Lb_Col,My_mod,PgPy, Units);
                elseif ~contains(SectionC, 'HSS')==0
                    fprintf(INP,'Spring_Column_HSS %7d %7d %7d $E $fy %.4f %.4f %.4f %.4f %.4f; ', SpringID,iNode,jNode,SecDataC.Ix(idx), SecDataC.h_t(idx),L_Col,My_mod,PgPy);
                end
            else
                fprintf(INP,'Spring_Rigid %7d %7d %7d; ', SpringID,iNode,jNode);
            end

        end

    elseif Fi==NStory+1 && NStory==1

        for Axis=1:NBay+1
            Bay=max(1,Axis-1);

            Section=MF_COLUMNS{Si,Axis};
            SectionC=Section;
            [SecDataC,idx]=load_SecData(Section,Units);

            Section=MF_BEAMS{Fi-1,Bay};
            [SecDataB1,idxB1]=load_SecData(Section,Units);

            L_Col  =  HStory(Si) - 0.5*SecDataB1.d(idxB1);
            Ls_Col  = L_Col*0.5;
            Lb_Col =  L_Col;

            [My_mod,Py]=columnStrength(SectionC,SecDataC,idx,fy,Ry_column,1.1);
            Py_Col(Si,Axis)   = Py;
            PgPy = Pred(Si,Axis)/Py;

            iNode = 100*Fi+10*Axis+01;
            jNode = 400000+1000*Fi+100*Axis+01;
            SpringID=900000+Fi*1000+Axis*100+01;

            if ColElementOption==1
                if ~contains(SectionC, 'W')==0
                    fprintf(INP,'Spring_Column_WideFlange %7d %7d %7d $E $fy %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %d; ', SpringID,iNode,jNode,SecDataC.Ix(idx),SecDataC.d(idx), SecDataC.h_tw(idx), SecDataC.bf_tf(idx),SecDataC.ry(idx),L_Col,Ls_Col,Lb_Col,My_mod,PgPy, Units);
                elseif ~contains(SectionC, 'HSS')==0
                    fprintf(INP,'Spring_Column_HSS %7d %7d %7d $E $fy %.4f %.4f %.4f %.4f %.4f; ', SpringID,iNode,jNode,SecDataC.Ix(idx), SecDataC.h_t(idx),L_Col,My_mod,PgPy);
                end
            else
                fprintf(INP,'Spring_Rigid %7d %7d %7d; ', SpringID,iNode,jNode);
            end

        end

    elseif Fi==1

        for Axis=1:NBay+1
            Bay=max(1,Axis-1);

            Section=MF_COLUMNS{Si,Axis};
            SectionC=Section;
            [SecDataC,idx]=load_SecData(Section,Units);

            Section=MF_BEAMS{Fi,Bay};
            [SecDataB1,idxB1]=load_SecData(Section,Units);

            L_Col  =  HStory(Si) - 0.5*SecDataB1.d(idxB1);
            Ls_Col =  L_Col*0.5;
            Lb_Col =  L_Col;

            [My_mod,Py]=columnStrength(SectionC,SecDataC,idx,fy,Ry_column,1.1);
            Py_Col(Si,Axis)   = Py;
            PgPy = Pred(Si,Axis)/Py;

            iNode = (10*Fi+Axis)*10;
            jNode = 100*Fi+10*Axis+03;
            SpringID=900000+Fi*1000+Axis*100+03;

            if ColElementOption==1
                if ~contains(SectionC, 'W')==0
                    fprintf(INP,'Spring_Column_WideFlange %7d %7d %7d $E $fy %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %d; ', SpringID,iNode,jNode,SecDataC.Ix(idx),SecDataC.d(idx), SecDataC.h_tw(idx), SecDataC.bf_tf(idx),SecDataC.ry(idx),L_Col,Ls_Col,Lb_Col,My_mod,PgPy, Units);
                elseif ~contains(SectionC, 'HSS')==0
                    fprintf(INP,'Spring_Column_HSS %7d %7d %7d $E $fy %.4f %.4f %.4f %.4f %.4f; ', SpringID,iNode,jNode,SecDataC.Ix(idx), SecDataC.h_t(idx),L_Col,My_mod,PgPy);
                end
            else
                fprintf(INP,'Spring_Rigid %7d %7d %7d; ', SpringID,iNode,jNode);
            end

        end
    end

    fprintf(INP,'\n');
end
fprintf(INP,'\n');
end

function [My,Py]=columnStrength(section,data,index,fy,Ry_column,hssFactor)
% Use expected yield for both WF capacities. Tcl supplies cyclic hardening.
% Retain the original HSS moment factor and nominal axial yield capacity.
if contains(section,'HSS')
    My=hssFactor*data.Zx(index)*fy;
    Py=data.Area(index)*fy;
else
    validateattributes(Ry_column,{'numeric'},{'scalar','positive','finite'});
    Fye=Ry_column*fy;
    My=data.Zx(index)*Fye;
    Py=data.Area(index)*Fye;
end
end
