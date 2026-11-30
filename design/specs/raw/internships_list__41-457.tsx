const assetPathPrefix = "https://www.figma.com/api/mcp/asset/fcfb3089-2c6b-4225-9f61-974086d77a51";
const imgBookmarkLight = `${assetPathPrefix}/f323e.svg`;
const imgFileDockLight = `${assetPathPrefix}/4891d.svg`;
const imgSearchLight = `${assetPathPrefix}/45235.svg`;
const imgArrowAltLeftAlt = `${assetPathPrefix}/abb66.svg`;
const imgSort = `${assetPathPrefix}/e56ed.svg`;
const imgHomeLight = `${assetPathPrefix}/0fcc9.svg`;
const imgDeskLight = `${assetPathPrefix}/dd2e9.svg`;
const imgOrderLight = `${assetPathPrefix}/ef906.svg`;
const imgUserLight = `${assetPathPrefix}/1373b.svg`;
const imgDateTodayDuotoneLine = `${assetPathPrefix}/6f4b3.svg`;
const imgEditDuotoneLine = `${assetPathPrefix}/99206.svg`;
const imgAffiliateMarketing = `${assetPathPrefix}/c9341.svg`;
const imgCode = `${assetPathPrefix}/3d4b5.svg`;

function Frame60({ className }: { className?: string }) {
  return (
    <div className={className || "bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] overflow-clip relative rounded-[20px] w-[60px]"} data-node-id="36:468">
      <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="36:467">
        Full time
      </p>
    </div>
  );
}

function BookmarkLight({ className }: { className?: string }) {
  return (
    <div className={className || "relative size-[24px]"} data-node-id="41:534" data-name="Bookmark_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgBookmarkLight} />
    </div>
  );
}

function FileDockLight({ className }: { className?: string }) {
  return (
    <div className={className || "relative size-[24px]"} data-node-id="37:684" data-name="File_dock_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgFileDockLight} />
    </div>
  );
}

function SearchLight({ className }: { className?: string }) {
  return (
    <div className={className || "relative size-[24px]"} data-node-id="33:644" data-name="Search_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgSearchLight} />
    </div>
  );
}

function ArrowAltLeftAlt({ className }: { className?: string }) {
  return (
    <div className={className || "absolute left-[16px] size-[24px] top-[62px]"} data-node-id="41:469" data-name="Arrow_alt_left_alt">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgArrowAltLeftAlt} />
    </div>
  );
}

function Sort({ className }: { className?: string }) {
  return (
    <div className={className || "absolute left-[304px] size-[24px] top-[4px]"} data-node-id="41:480" data-name="Sort">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgSort} />
    </div>
  );
}

function BookmarkLight1({ className }: { className?: string }) {
  return (
    <div className={className || "absolute left-[320px] size-[24px] top-[18px]"} data-node-id="41:534" data-name="Bookmark_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgBookmarkLight} />
    </div>
  );
}

function DateTodayDuotoneLine({ className }: { className?: string }) {
  return (
    <div className={className || "absolute left-[3px] size-[24px] top-[3px]"} data-node-id="41:641" data-name="Date_today_duotone_line">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgDateTodayDuotoneLine} />
    </div>
  );
}

function EditDuotoneLine({ className }: { className?: string }) {
  return (
    <div className={className || "absolute left-[3px] size-[24px] top-[3px]"} data-node-id="41:648" data-name="Edit_duotone_line">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgEditDuotoneLine} />
    </div>
  );
}

export default function IntershipsList() {
  return (
    <div className="bg-white relative size-full" data-node-id="41:457" data-name="interships list">
      <CodeConnectSnippet data-node-id="41:458" data-name="Status bar - iPhone">
        {/* iOS and iPadOS 26 component */}
        <StatusBarIPhone textTime="9:41" time="9:41" />
      </CodeConnectSnippet>
      <ArrowAltLeftAlt />
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[92px] not-italic text-[16px] text-black text-center top-[65px] whitespace-nowrap" data-node-id="41:472">
        Internships
      </p>
      <div className="absolute bg-[rgba(77,141,255,0.17)] border border-[rgba(91,84,84,0.27)] border-solid h-[35px] left-[29px] overflow-clip rounded-[20px] top-[98px] w-[337px]" data-node-id="41:474">
        <SearchLight className="absolute left-[9px] size-[24px] top-[4px]" />
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[101.5px] not-italic text-[14px] text-[rgba(77,141,255,0.42)] text-center top-[7px] whitespace-nowrap" data-node-id="41:476">
          Search internships..
        </p>
        <Sort />
      </div>
      <div className="absolute bg-[rgba(29,77,161,0.15)] border border-[rgba(29,77,161,0.38)] border-solid h-[25px] left-[33px] overflow-clip rounded-[20px] top-[147px] w-[43px]" data-node-id="41:485">
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[20.5px] not-italic text-[#5b5454] text-[14px] text-center top-[3px] whitespace-nowrap" data-node-id="41:486">
          All
        </p>
      </div>
      <div className="absolute bg-[rgba(29,77,161,0.15)] border border-[rgba(29,77,161,0.38)] border-solid h-[25px] left-[calc(25%+7.5px)] overflow-clip rounded-[20px] top-[147px] w-[75px]" data-node-id="41:488">
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[37px] not-italic text-[#5b5454] text-[14px] text-center top-[3px] whitespace-nowrap" data-node-id="41:489">
          Full-time
        </p>
      </div>
      <div className="absolute bg-[rgba(29,77,161,0.15)] border border-[rgba(29,77,161,0.38)] border-solid h-[25px] left-1/2 overflow-clip rounded-[20px] top-[147px] w-[75px]" data-node-id="41:491">
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[37.5px] not-italic text-[#5b5454] text-[14px] text-center top-[3px] whitespace-nowrap" data-node-id="41:492">
          Part-time
        </p>
      </div>
      <div className="absolute bg-[rgba(29,77,161,0.15)] border border-[rgba(29,77,161,0.38)] border-solid h-[25px] left-[calc(75%-3.5px)] overflow-clip rounded-[20px] top-[147px] w-[75px]" data-node-id="41:494">
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[37.5px] not-italic text-[#5b5454] text-[14px] text-center top-[3px] whitespace-nowrap" data-node-id="41:495">
          Remote
        </p>
      </div>
      <div className="absolute border border-[rgba(77,141,255,0.4)] border-solid h-[81px] left-0 overflow-clip rounded-tl-[10px] rounded-tr-[10px] top-[763px] w-[390px]" data-node-id="41:497">
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[31px] not-italic text-[12px] text-[rgba(0,0,0,0.5)] text-center top-[54px] whitespace-nowrap" data-node-id="41:498">
          Home
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[135.5px] not-italic text-[12px] text-[rgba(0,0,0,0.5)] text-center top-[54px] whitespace-nowrap" data-node-id="41:499">
          internships
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[344.5px] not-italic text-[12px] text-[rgba(0,0,0,0.5)] text-center top-[54px] whitespace-nowrap" data-node-id="41:500">
          Profile
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[238px] not-italic text-[12px] text-[rgba(0,0,0,0.5)] text-center top-[54px] whitespace-nowrap" data-node-id="41:501">
          Applications
        </p>
        <div className="absolute left-[19px] overflow-clip rounded-[20px] size-[25px] top-[19px]" data-node-id="41:502">
          <div className="absolute left-px size-[24px] top-0" data-node-id="41:503" data-name="Home_light">
            <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgHomeLight} />
          </div>
        </div>
        <div className="absolute left-[122px] overflow-clip rounded-[20px] size-[25px] top-[19px]" data-node-id="41:504">
          <div className="absolute left-px size-[24px] top-0" data-node-id="41:505" data-name="Desk_light">
            <div className="absolute inset-[0_-83.33%_-145.83%_0]">
              <img alt="" className="block max-w-none size-full" src={imgDeskLight} />
            </div>
          </div>
        </div>
        <div className="absolute left-[225px] overflow-clip rounded-[20px] size-[25px] top-[19px]" data-node-id="41:506">
          <div className="absolute left-0 size-[24px] top-px" data-node-id="41:507" data-name="Order_light">
            <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgOrderLight} />
          </div>
        </div>
        <div className="absolute left-[328px] overflow-clip rounded-[20px] size-[25px] top-[19px]" data-node-id="41:508">
          <div className="absolute left-px size-[24px] top-0" data-node-id="41:509" data-name="User_light">
            <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgUserLight} />
          </div>
        </div>
      </div>
      <div className="absolute border border-[rgba(29,77,161,0.31)] border-solid h-[100px] left-[15px] overflow-clip rounded-[20px] top-[198px] w-[358px]" data-node-id="41:525">
        <BookmarkLight1 />
        <div className="absolute bg-[rgba(29,77,161,0.35)] left-[14px] overflow-clip rounded-[20px] size-[30px] top-[15px]" data-node-id="41:550">
          <FileDockLight className="absolute left-[3px] size-[24px] top-[3px]" />
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[155px] not-italic text-[12px] text-black text-center top-[14px] whitespace-nowrap" data-node-id="41:557">
          Frontend Development Intern
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[117px] not-italic text-[#5b5454] text-[12px] text-center top-[31px] whitespace-nowrap" data-node-id="41:559">
          Tech Solutions
        </p>
        <Frame60 className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[148px] overflow-clip rounded-[20px] top-[60px] w-[60px]" />
        <div className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[74px] overflow-clip rounded-[20px] top-[60px] w-[60px]" data-node-id="41:569">
          <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="I41:569;36:467">
            Hybird
          </p>
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[314px] not-italic text-[12px] text-[rgba(91,84,84,0.47)] text-center top-[75px] whitespace-nowrap" data-node-id="61:956">
          Dec 12,2026
        </p>
      </div>
      <div className="absolute border border-[rgba(29,77,161,0.31)] border-solid h-[100px] left-[18px] overflow-clip rounded-[20px] top-[312px] w-[358px]" data-node-id="41:526">
        <BookmarkLight className="absolute left-[320px] size-[24px] top-[18px]" />
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold h-[15px] leading-[normal] left-[131.5px] not-italic text-[12px] text-black text-center top-[21px] w-[117px]" data-node-id="41:572">
          Data Analysis Intern
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[107.5px] not-italic text-[#5b5454] text-[12px] text-center top-[38px] whitespace-nowrap" data-node-id="41:574">
          Global Tech
        </p>
        <Frame60 className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[148px] overflow-clip rounded-[20px] top-[60px] w-[60px]" />
        <div className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[74px] overflow-clip rounded-[20px] top-[60px] w-[60px]" data-node-id="41:579">
          <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="I41:579;36:467">
            Remote
          </p>
        </div>
        <div className="absolute bg-[rgba(29,77,161,0.35)] left-[14px] overflow-clip rounded-[20px] size-[30px] top-[15px]" data-node-id="41:612">
          <DateTodayDuotoneLine />
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[309px] not-italic text-[12px] text-[rgba(91,84,84,0.47)] text-center top-[75px] whitespace-nowrap" data-node-id="61:958">
          Dec 15,2026
        </p>
      </div>
      <div className="absolute border border-[rgba(29,77,161,0.31)] border-solid h-[100px] left-[15px] overflow-clip rounded-[20px] top-[426px] w-[358px]" data-node-id="41:528">
        <BookmarkLight className="absolute left-[320px] size-[24px] top-[18px]" />
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold h-[15px] leading-[normal] left-[131.5px] not-italic text-[12px] text-black text-center top-[21px] w-[117px]" data-node-id="41:582">
          UI/UX Design intern
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[107.5px] not-italic text-[#5b5454] text-[12px] text-center top-[38px] whitespace-nowrap" data-node-id="41:584">
          Creative
        </p>
        <div className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[74px] overflow-clip rounded-[20px] top-[60px] w-[60px]" data-node-id="41:586">
          <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="I41:586;36:467">
            on-site
          </p>
        </div>
        <div className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[148px] overflow-clip rounded-[20px] top-[60px] w-[60px]" data-node-id="41:589">
          <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="I41:589;36:467">
            Part time
          </p>
        </div>
        <div className="absolute bg-[rgba(29,77,161,0.35)] left-[14px] overflow-clip rounded-[20px] size-[30px] top-[15px]" data-node-id="41:619">
          <EditDuotoneLine />
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[309px] not-italic text-[12px] text-[rgba(91,84,84,0.47)] text-center top-[75px] whitespace-nowrap" data-node-id="61:960">
          Dec 10,2026
        </p>
      </div>
      <div className="absolute border border-[rgba(29,77,161,0.31)] border-solid h-[100px] left-[18px] overflow-clip rounded-[20px] top-[540px] w-[358px]" data-node-id="41:530">
        <BookmarkLight className="absolute left-[320px] size-[24px] top-[18px]" />
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold h-[15px] leading-[normal] left-[119.5px] not-italic text-[12px] text-black text-center top-[20px] w-[117px]" data-node-id="41:592">
          Marketing Intern
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[114.5px] not-italic text-[#5b5454] text-[12px] text-center top-[35px] whitespace-nowrap" data-node-id="41:594">
          Dright Media
        </p>
        <div className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[74px] overflow-clip rounded-[20px] top-[60px] w-[60px]" data-node-id="41:596">
          <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="I41:596;36:467">
            Remote
          </p>
        </div>
        <Frame60 className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[148px] overflow-clip rounded-[20px] top-[60px] w-[60px]" />
        <div className="absolute bg-[rgba(29,77,161,0.35)] left-[14px] overflow-clip rounded-[20px] size-[30px] top-[15px]" data-node-id="41:626">
          <div className="absolute left-[3px] size-[24px] top-[3px]" data-node-id="41:652" data-name="Affiliate Marketing">
            <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgAffiliateMarketing} />
          </div>
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[309px] not-italic text-[12px] text-[rgba(91,84,84,0.47)] text-center top-[75px] whitespace-nowrap" data-node-id="61:962">
          Dec 12,2026
        </p>
      </div>
      <div className="absolute border border-[rgba(29,77,161,0.31)] border-solid h-[100px] left-[19px] overflow-clip rounded-[20px] top-[654px] w-[358px]" data-node-id="41:532">
        <BookmarkLight className="absolute left-[320px] size-[24px] top-[18px]" />
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[155px] not-italic text-[12px] text-black text-center top-[14px] whitespace-nowrap" data-node-id="41:602">
          Backend Development Intern
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[114.5px] not-italic text-[#5b5454] text-[12px] text-center top-[35px] whitespace-nowrap" data-node-id="41:604">
          IT Core
        </p>
        <div className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[74px] overflow-clip rounded-[20px] top-[60px] w-[60px]" data-node-id="41:606">
          <p className="[word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[9px] not-italic text-[#1d4da1] text-[10px] top-0 whitespace-nowrap" data-node-id="I41:606;36:467">
            Hybird
          </p>
        </div>
        <Frame60 className="absolute bg-[rgba(29,77,161,0.3)] border border-[rgba(29,77,161,0.5)] border-solid h-[15px] left-[148px] overflow-clip rounded-[20px] top-[60px] w-[60px]" />
        <div className="absolute bg-[rgba(29,77,161,0.35)] left-[14px] overflow-clip rounded-[20px] size-[30px] top-[15px]" data-node-id="41:633">
          <div className="absolute left-[3px] size-[24px] top-[3px]" data-node-id="41:656" data-name="Code">
            <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgCode} />
          </div>
        </div>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[309px] not-italic text-[12px] text-[rgba(91,84,84,0.47)] text-center top-[75px] whitespace-nowrap" data-node-id="61:964">
          Dec 23,2026
        </p>
      </div>
    </div>
  );
}
