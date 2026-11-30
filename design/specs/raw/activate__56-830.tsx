const assetPathPrefix = "https://www.figma.com/api/mcp/asset/946d09c4-3518-4250-9ce6-c8ea7d4ed120";
const imgLayer51 = `${assetPathPrefix}/c4467.svg`;
const imgCheckRingLight = `${assetPathPrefix}/8ce89.svg`;
const imgBookDuotone = `${assetPathPrefix}/0da8b.svg`;
const imgUnlockLight = `${assetPathPrefix}/7f482.svg`;
const imgArrowLeftLight = `${assetPathPrefix}/fe328.svg`;

function CheckRingLight({ className }: { className?: string }) {
  return (
    <div className={className || "absolute left-[39px] size-[24px] top-[6px]"} data-node-id="56:880" data-name="Check_ring_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgCheckRingLight} />
    </div>
  );
}

function BookDuotone({ className }: { className?: string }) {
  return (
    <div className={className || "absolute left-[10px] size-[24px] top-[18px]"} data-node-id="56:890" data-name="Book_duotone">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgBookDuotone} />
    </div>
  );
}

function ArrowLeftLight({ className }: { className?: string }) {
  return (
    <div className={className || "absolute left-[calc(25%+41.5px)] size-[20px] top-[723px]"} data-node-id="56:925" data-name="Arrow_left_light">
      <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgArrowLeftLight} />
    </div>
  );
}

export default function Activate() {
  return (
    <div className="bg-white relative size-full" data-node-id="56:830" data-name="activate">
      <CodeConnectSnippet data-node-id="56:831" data-name="Status bar - iPhone">
        {/* iOS and iPadOS 26 component */}
        <StatusBarIPhone textTime="9:41" time="9:41" />
      </CodeConnectSnippet>
      <div className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal h-[34px] leading-[0] left-[196px] not-italic text-[12px] text-[rgba(91,84,84,0.54)] text-center top-[111px] w-[390px]" data-node-id="56:832">
        <p className="leading-[normal] mb-0">Please contact your college placement coordinator for a fresh activation link if this verification the token lasts 24 hours.</p>
        <p className="leading-[normal] mb-0">and the token expired after 60 minutes</p>
        <p className="leading-[normal]">​</p>
      </div>
      <div className="absolute bg-[rgba(220,38,38,0.2)] h-[108px] left-[16px] overflow-clip rounded-[20px] top-[69px] w-[358px]" data-node-id="56:875">
        <div className="absolute inset-[8.33%_89.94%_68.52%_3.07%]" data-node-id="56:871" data-name="Layer 51">
          <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgLayer51} />
        </div>
        <p className="[word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold inset-[8.33%_46.93%_75.93%_11.73%] leading-[normal] not-italic text-[#dc2626] text-[14px] text-center whitespace-nowrap" data-node-id="56:876">
          Link Expired or invalid
        </p>
      </div>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[195.5px] not-italic text-[16px] text-black text-center top-[269px] whitespace-nowrap" data-node-id="56:878">
        Set Your Academic Password
      </p>
      <div className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[0] left-[209.5px] not-italic text-[#5b5454] text-[12px] text-center top-[310px] whitespace-nowrap" data-node-id="56:879">
        <p className="leading-[normal] mb-0 whitespace-pre">{`Create Your new Password to activate your college `}</p>
        <p className="leading-[normal] whitespace-pre">Provisioned account.</p>
      </div>
      <div className="absolute bg-[rgba(22,163,74,0.3)] h-[36px] left-[16px] overflow-clip rounded-[20px] top-[211px] w-[358px]" data-node-id="56:884">
        <CheckRingLight />
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[198px] not-italic text-[12px] text-[rgba(22,163,74,0.5)] text-center top-[11px] whitespace-nowrap" data-node-id="56:877">{`Student Account Activation & Password Setup`}</p>
      </div>
      <div className="absolute bg-[rgba(29,77,161,0.27)] h-[78px] left-[17px] overflow-clip rounded-[20px] top-[353px] w-[358px]" data-node-id="56:885">
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[82px] not-italic text-[#5b5454] text-[10px] text-center top-[19px] whitespace-nowrap" data-node-id="56:886">
          Provisioned ID
        </p>
        <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[123.5px] not-italic text-[12px] text-black text-center top-[37px] whitespace-nowrap" data-node-id="56:887">
          std-2024-91048@nahda.edu
        </p>
        <div className="absolute bg-[rgba(22,163,74,0.5)] h-[27px] left-[275px] overflow-clip rounded-[20px] top-[29px] w-[71px]" data-node-id="56:888">
          <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Semi_Bold'] font-semibold leading-[normal] left-[35px] not-italic text-[12px] text-center text-white top-[6px] whitespace-nowrap" data-node-id="56:889">
            Verified
          </p>
        </div>
        <BookDuotone />
      </div>
      <div className="absolute border-[#5b5454] border-b border-solid content-stretch flex gap-[10px] items-center left-[17px] overflow-clip p-[13px] rounded-[10px] top-[480px] w-[358px]" data-node-id="50:927">
        <div className="relative shrink-0 size-[24px]" data-node-id="50:928" data-name="Unlock_light">
          <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgUnlockLight} />
        </div>
        <p className="[word-break:break-word] font-['Inter:Regular'] font-normal leading-[normal] not-italic relative shrink-0 text-[12px] text-[rgba(91,84,84,0.63)] text-center whitespace-nowrap" data-node-id="56:906">
          Enter at least 8 characters
        </p>
      </div>
      <div className="absolute border-[#5b5454] border-b border-solid content-stretch flex gap-[10px] items-center left-[17px] overflow-clip p-[13px] rounded-[10px] top-[570px] w-[358px]" data-node-id="56:899">
        <div className="relative shrink-0 size-[24px]" data-node-id="56:900" data-name="Unlock_light">
          <img alt="" className="absolute block inset-0 max-w-none size-full" src={imgUnlockLight} />
        </div>
        <p className="[word-break:break-word] font-['Inter:Regular'] font-normal leading-[normal] not-italic relative shrink-0 text-[12px] text-[rgba(91,84,84,0.63)] text-center whitespace-nowrap" data-node-id="56:907">
          Re-enter your password
        </p>
      </div>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[71.5px] not-italic text-[#5b5454] text-[16px] text-center top-[461px] whitespace-nowrap" data-node-id="56:897">
        New Password
      </p>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[86px] not-italic text-[#5b5454] text-[16px] text-center top-[544px] whitespace-nowrap" data-node-id="50:925">
        Confirm password
      </p>
      <div className="absolute bg-[var(--color-11,#1d4da1)] border border-[#eaf2ff] border-solid content-stretch flex items-center justify-center left-[15px] overflow-clip px-[160px] py-[16px] rounded-[10px] top-[658px] w-[360px]" data-node-id="56:911">
        <p className="[word-break:break-word] font-['Inter:Semi_Bold'] font-semibold leading-[normal] not-italic relative shrink-0 text-[16px] text-center text-white whitespace-nowrap" data-node-id="56:912">{`Activate Accounts & Sign In`}</p>
      </div>
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Medium'] font-medium leading-[normal] left-[calc(25%+103.5px)] not-italic text-[#1d4da1] text-[12px] text-center top-[726px] whitespace-nowrap" data-node-id="56:924">
        Return to login
      </p>
      <ArrowLeftLight />
      <p className="-translate-x-1/2 [word-break:break-word] absolute font-['Inter:Regular'] font-normal leading-[normal] left-[110px] not-italic text-[#dc2626] text-[12px] text-center top-[628px] whitespace-nowrap" data-node-id="56:916">
        please enter 8-50 characters
      </p>
    </div>
  );
}
