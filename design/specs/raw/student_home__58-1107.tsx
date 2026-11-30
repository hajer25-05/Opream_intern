const assetPathPrefix = "https://www.figma.com/api/mcp/asset/92d397fc-9732-4ed2-a821-b37c29111f9a";
const imgPinLight = `${assetPathPrefix}/a9b12.svg`;
const imgArhiveAltBigLight = `${assetPathPrefix}/28166.svg`;
const imgBellLight = `${assetPathPrefix}/64ffa.svg`;
const imgFrame55 = `${assetPathPrefix}/d55fb.png`;
const imgFrame59 = `${assetPathPrefix}/a0318.png`;
const imgFrame60 = `${assetPathPrefix}/9ca05.png`;
const imgSearchLight = `${assetPathPrefix}/5afba.svg`;
const imgPinLight1 = `${assetPathPrefix}/fe758.svg`;
const imgArhiveLight = `${assetPathPrefix}/67751.svg`;
const imgHomeLight = `${assetPathPrefix}/5ff1f.svg`;
const imgDeskLight = `${assetPathPrefix}/dd2e9.svg`;
const imgOrderLight = `${assetPathPrefix}/ef906.svg`;
const imgUserLight = `${assetPathPrefix}/1373b.svg`;
const imgPrintLight = `${assetPathPrefix}/7779c.svg`;

function Frame60({ className }: { className?: string }) {
  return (
    <div className={className || "bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] overflow-clip relative rounded-[20px] w-[60px]"} data-node-id="50:988">
      <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="50:989">
        Full time
      </p>
    </div>
  );
}

function PinLight({ className }: { className?: string }) {
  return (
    <div className={className || "relative size-[20px]"} data-node-id="50:982" data-name="Pin_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgPinLight} />
    </div>
  );
}

function ArhiveAltBigLight({ className }: { className?: string }) {
  return (
    <div className={className || "relative size-[24px]"} data-node-id="50:994" data-name="Arhive_alt_big_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgArhiveAltBigLight} />
    </div>
  );
}

function BellLight({ className }: { className?: string }) {
  return (
    <div className={className || "relative size-[24px]"} data-node-id="50:957" data-name="Bell_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgBellLight} />
    </div>
  );
}

export default function StudentHome() {
  return (
    <div className="bg-white relative size-full" data-node-id="58:1107" data-name="student home">
      <CodeConnectSnippet data-node-id="58:1108" data-name="Status bar - iPhone">
        {/* iOS and iPadOS 26 component */}
        <StatusBarIPhone textTime="9:41" time="9:41" />
      </CodeConnectSnippet>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[61.5px] not-italic text-[16px] text-black text-center top-[76px] whitespace-nowrap" data-node-id="58:1109">
        Hello, Sama
      </p>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[125.5px] not-italic text-[#5b5454] text-[14px] text-center top-[95px] whitespace-nowrap" data-node-id="58:1110">
        Keep going, your future is ahead!
      </p>
      <BellLight className="absolute left-[calc(75%+40.5px)] size-[24px] top-[67px]" />
      <div className="absolute bg-[rgba(77,141,255,0.17)] border border-[rgba(91,84,84,0.27)] border-solid h-[35px] left-[16px] overflow-clip rounded-[20px] top-[128px] w-[337px]" data-node-id="58:1112">
        <div className="absolute left-[9px] size-[24px] top-[4px]" data-node-id="58:1113" data-name="Search_light">
          <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgSearchLight} />
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[101.5px] not-italic text-[14px] text-[rgba(77,141,255,0.42)] text-center top-[7px] whitespace-nowrap" data-node-id="58:1114">
          Search internships..
        </p>
      </div>
      <div className="absolute h-[152px] left-[16px] overflow-clip rounded-[20px] top-[187px] w-[358px]" data-node-id="58:1115">
        <div aria-hidden className="absolute inset-0 pointer-events-none rounded-[20px]">
          <img alt="" className="absolute max-w-none object-cover rounded-[20px] size-full" src={imgFrame55} />
          <div className="absolute bg-[rgba(29,77,161,0.5)] inset-0 rounded-[20px]" />
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[88px] not-italic text-[14px] text-center text-white top-[18px] whitespace-nowrap" data-node-id="58:1116">
          Your Internship Journey
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[81.5px] not-italic text-[12px] text-center text-white top-[45px] whitespace-nowrap" data-node-id="58:1117">{`Complete your application `}</p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[72.5px] not-italic text-[12px] text-center text-white top-[64px] whitespace-nowrap" data-node-id="58:1118">
          and take the next step.
        </p>
      </div>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[88px] not-italic text-[#1f1f24] text-[20px] text-center top-[359px] whitespace-nowrap" data-node-id="58:1122">
        Opportunities
      </p>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[calc(75%+54px)] not-italic text-[12px] text-[color:var(--color-11,#1d4da1)] text-center top-[363px] whitespace-nowrap" data-node-id="58:1123">
        See all
      </p>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[calc(75%+54px)] not-italic text-[12px] text-[color:var(--color-11,#1d4da1)] text-center top-[631px] whitespace-nowrap" data-node-id="58:1124">
        See all
      </p>
      <div className="absolute border border-[rgba(29,77,161,0.19)] border-solid h-[103px] left-[16px] overflow-clip rounded-[20px] top-[392px] w-[358px]" data-node-id="58:1125">
        <div className="absolute left-[15px] size-[45px] top-[21px]" data-node-id="58:1126">
          <img alt="" className="absolute inset-0 max-w-none object-cover pointer-events-none size-full" src={imgFrame59} />
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[115px] not-italic text-[#5b5454] text-[12px] text-center top-[14px] whitespace-nowrap" data-node-id="58:1127">
          Tech Solutions
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[157.5px] not-italic text-[12px] text-black text-center top-[35px] whitespace-nowrap" data-node-id="58:1128">
          Software Development Intern
        </p>
        <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[94px] not-italic text-[#5b5454] text-[12px] top-[59px] whitespace-nowrap" data-node-id="58:1129">
          Cairo
        </p>
        <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[170px] not-italic text-[#5b5454] text-[12px] top-[59px] whitespace-nowrap" data-node-id="58:1130">
          Remote
        </p>
        <div className="absolute left-[74px] size-[20px] top-[56px]" data-node-id="58:1131" data-name="Pin_light">
          <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgPinLight1} />
        </div>
        <div className="absolute left-[145px] size-[20px] top-[57px]" data-node-id="58:1132" data-name="Arhive_light">
          <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgArhiveLight} />
        </div>
        <Frame60 className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[74px] overflow-clip rounded-[20px] top-[82px] w-[60px]" />
      </div>
      <div className="absolute border border-[rgba(29,77,161,0.19)] border-solid h-[103px] left-[16px] overflow-clip rounded-[20px] top-[507px] w-[358px]" data-node-id="58:1134">
        <div className="absolute left-[15px] size-[45px] top-[21px]" data-node-id="58:1135">
          <img alt="" className="absolute inset-0 max-w-none object-cover pointer-events-none size-full" src={imgFrame60} />
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[107.5px] not-italic text-[#5b5454] text-[12px] text-center top-[9px] whitespace-nowrap" data-node-id="58:1136">
          Global Tech
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[131.5px] not-italic text-[12px] text-black text-center top-[35px] whitespace-nowrap" data-node-id="58:1137">
          Data Analysis Intern
        </p>
        <ArhiveAltBigLight className="absolute left-[142px] size-[24px] top-[54px]" />
        <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[171px] not-italic text-[#5b5454] text-[12px] top-[59px] whitespace-nowrap" data-node-id="58:1139">
          Hybird
        </p>
        <PinLight className="absolute left-[74px] size-[20px] top-[56px]" />
        <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[94px] not-italic text-[#5b5454] text-[12px] top-[59px] whitespace-nowrap" data-node-id="58:1141">
          Giza
        </p>
        <Frame60 className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[74px] overflow-clip rounded-[20px] top-[82px] w-[60px]" />
      </div>
      <div className="absolute border border-[rgba(29,77,161,0.19)] border-solid h-[103px] left-[16px] overflow-clip rounded-[20px] top-[656px] w-[358px]" data-node-id="58:1143">
        <div className="absolute left-[15px] size-[45px] top-[21px]" data-node-id="58:1144">
          <img alt="" className="absolute inset-0 max-w-none object-cover pointer-events-none size-full" src={imgFrame59} />
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[155px] not-italic text-[12px] text-black text-center top-[14px] whitespace-nowrap" data-node-id="58:1145">
          Frontend Development Intern
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[117px] not-italic text-[#5b5454] text-[12px] text-center top-[31px] whitespace-nowrap" data-node-id="58:1146">
          Tech Solutions
        </p>
        <div className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[284px] overflow-clip rounded-[20px] top-[50px] w-[60px]" data-node-id="58:1147">
          <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="I58:1147;50:989">
            ​
          </p>
        </div>
        <p className="[word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[289px] not-italic text-[#1d4da1] text-[9px] top-[51px] whitespace-nowrap" data-node-id="58:1148">
          In Progress
        </p>
      </div>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[98.5px] not-italic text-[20px] text-black text-center top-[627px] whitespace-nowrap" data-node-id="58:1149">
        Your Applicatins
      </p>
      <div className="absolute border border-[rgba(77,141,255,0.4)] border-solid h-[81px] left-0 overflow-clip rounded-tl-[10px] rounded-tr-[10px] top-[763px] w-[390px]" data-node-id="58:1150">
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[36px] not-italic text-[12px] text-[rgba(0,0,0,0.5)] text-center top-[51px] whitespace-nowrap" data-node-id="58:1151">
          Home
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[168.5px] not-italic text-[12px] text-[rgba(0,0,0,0.5)] text-center top-[51px] whitespace-nowrap" data-node-id="58:1152">
          internships
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[345.5px] not-italic text-[12px] text-[rgba(0,0,0,0.5)] text-center top-[53px] whitespace-nowrap" data-node-id="58:1153">
          Profile
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[262px] not-italic text-[12px] text-[rgba(0,0,0,0.5)] text-center top-[51px] whitespace-nowrap" data-node-id="58:1154">
          Applications
        </p>
        <div className="absolute left-[19px] overflow-clip rounded-[20px] size-[25px] top-[19px]" data-node-id="58:1155">
          <div className="absolute left-px size-[24px] top-0" data-node-id="58:1156" data-name="Home_light">
            <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgHomeLight} />
          </div>
        </div>
        <div className="absolute left-[158px] overflow-clip rounded-[20px] size-[25px] top-[18px]" data-node-id="58:1157">
          <div className="absolute left-px size-[24px] top-0" data-node-id="58:1158" data-name="Desk_light">
            <div className="absolute inset-[0_-83.33%_-145.83%_0]">
              <img alt="" className="block max-w-none size-full" src={imgDeskLight} />
            </div>
          </div>
        </div>
        <div className="absolute left-[243px] overflow-clip rounded-[20px] size-[25px] top-[16px]" data-node-id="58:1159">
          <div className="absolute left-0 size-[24px] top-px" data-node-id="58:1160" data-name="Order_light">
            <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgOrderLight} />
          </div>
        </div>
        <div className="absolute left-[328px] overflow-clip rounded-[20px] size-[25px] top-[19px]" data-node-id="58:1161">
          <div className="absolute left-px size-[24px] top-0" data-node-id="58:1162" data-name="User_light">
            <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgUserLight} />
          </div>
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[95px] not-italic text-[12px] text-[rgba(0,0,0,0.5)] text-center top-[51px] whitespace-nowrap" data-node-id="58:1163">
          Exams
        </p>
        <div className="absolute left-[83px] size-[24px] top-[19px]" data-node-id="58:1164" data-name="Print_light">
          <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgPrintLight} />
        </div>
      </div>
    </div>
  );
}
