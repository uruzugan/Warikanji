import Foundation

enum EventWrapUpTextKey {
    case title, subtitle, overview, plannedPeople, recordedExpenses, payments
    case unpaidTransfers, remainingTasks, highlights, improvements, thankYou
    case edit, save, cancel, privateNotes, emptyNotes, preview, share, saveFailed
    case notEnded, nextEvent, lockedNotes, missingEvent
}

extension AppLanguage {
    func wrapUpText(_ key: EventWrapUpTextKey) -> String {
        let words: [String]
        switch key {
        case .title:
            words = ["終了まとめ・振り返り", "Wrap-up & Reflection", "总结与回顾", "總結與回顧", "마무리·돌아보기", "Resumen y reflexión", "Resumo e reflexão"]
        case .subtitle:
            words = ["記録を確認して次回に活かす", "Review records for next time", "回顾记录，为下次做准备", "回顧記錄，為下次做準備", "기록을 확인하고 다음에 활용", "Revisa lo ocurrido para la próxima vez", "Revise os registros para a próxima vez"]
        case .overview:
            words = ["開催記録", "Event Record", "活动记录", "活動記錄", "이벤트 기록", "Registro del evento", "Registro do evento"]
        case .plannedPeople:
            words = ["参加枠（実参加人数ではありません）", "Participant slots (not actual attendance)", "参与名额（非实际出席人数）", "參與名額（非實際出席人數）", "참가 인원 설정(실제 참석 인원 아님)", "Plazas (no asistencia real)", "Vagas (não presença real)"]
        case .recordedExpenses:
            words = ["記録費用", "Recorded Expenses", "已记录费用", "已記錄費用", "기록된 비용", "Gastos registrados", "Despesas registradas"]
        case .payments:
            words = ["精算状況", "Settlement Status", "结算状态", "結算狀態", "정산 상태", "Estado de liquidación", "Situação do acerto"]
        case .unpaidTransfers:
            words = ["未払いの送金件数", "Unpaid Transfers", "未支付转账笔数", "未支付轉帳筆數", "미결제 송금 건수", "Transferencias pendientes", "Transferências pendentes"]
        case .remainingTasks:
            words = ["未完了タスク（幹事限定を除く）", "Open Tasks (excluding private tasks)", "未完成任务（不含私密任务）", "未完成任務（不含私密任務）", "미완료 작업(비공개 제외)", "Tareas pendientes (sin las privadas)", "Tarefas pendentes (exceto privadas)"]
        case .highlights:
            words = ["よかった点", "What Went Well", "做得好的地方", "做得好的地方", "잘된 점", "Lo que salió bien", "O que deu certo"]
        case .improvements:
            words = ["次回改善メモ", "Notes for Next Time", "下次改进笔记", "下次改進筆記", "다음 개선 메모", "Notas para la próxima vez", "Notas para a próxima vez"]
        case .thankYou:
            words = ["お礼メッセージ", "Thank-you Message", "感谢消息", "感謝訊息", "감사 메시지", "Mensaje de agradecimiento", "Mensagem de agradecimento"]
        case .edit:
            words = ["メモを編集", "Edit Notes", "编辑笔记", "編輯筆記", "메모 편집", "Editar notas", "Editar notas"]
        case .save:
            words = ["保存", "Save", "保存", "儲存", "저장", "Guardar", "Salvar"]
        case .cancel:
            words = ["キャンセル", "Cancel", "取消", "取消", "취소", "Cancelar", "Cancelar"]
        case .privateNotes:
            words = ["この振り返りメモは端末内に保存し、共有文には含めません。", "These reflection notes stay on this device and are excluded from shared text.", "这些回顾笔记保存在本设备上，不会包含在分享文字中。", "這些回顧筆記儲存在本裝置上，不會包含在分享文字中。", "돌아보기 메모는 이 기기에 저장되며 공유 글에는 포함되지 않습니다.", "Estas notas se guardan en el dispositivo y no se incluyen al compartir.", "Estas notas ficam no dispositivo e não são incluídas no texto compartilhado."]
        case .emptyNotes:
            words = ["まだ記録されていません", "Not Recorded Yet", "尚未记录", "尚未記錄", "아직 기록이 없습니다", "Aún sin registrar", "Ainda não registrado"]
        case .preview:
            words = ["共有する内容を確認", "Preview Shared Text", "预览分享内容", "預覽分享內容", "공유 내용 확인", "Revisar contenido a compartir", "Revisar conteúdo a compartilhar"]
        case .share:
            words = ["この内容を共有", "Share This Text", "分享此内容", "分享此內容", "이 내용 공유", "Compartir este texto", "Compartilhar este texto"]
        case .saveFailed:
            words = ["保存できませんでした。入力内容は残っています。もう一度お試しください。", "Could not save. Your input is still here. Please try again.", "无法保存。输入内容已保留，请重试。", "無法儲存。輸入內容仍保留，請重試。", "저장하지 못했습니다. 입력 내용은 유지됩니다. 다시 시도하세요.", "No se pudo guardar. Tus datos siguen aquí. Inténtalo de nuevo.", "Não foi possível salvar. Seus dados continuam aqui. Tente novamente."]
        case .notEnded:
            words = ["開催期間はまだ終了していません。現在の記録を表示しています。", "The event has not ended yet. These are the current records.", "活动尚未结束，正在显示当前记录。", "活動尚未結束，正在顯示目前記錄。", "이벤트가 아직 끝나지 않았습니다. 현재 기록을 표시합니다.", "El evento aún no ha terminado. Se muestran los registros actuales.", "O evento ainda não terminou. Estes são os registros atuais."]
        case .nextEvent:
            words = ["同じ設定・メンバーで次回を作る", "Create the Next Event with These Members", "使用相同设置和成员创建下次活动", "使用相同設定與成員建立下次活動", "같은 설정과 멤버로 다음 이벤트 만들기", "Crear el próximo con los mismos miembros", "Criar o próximo com os mesmos membros"]
        case .lockedNotes:
            words = ["精算確定後も、このメモは編集できます。", "These notes can be edited after settlement is finalized.", "结算确定后仍可编辑这些笔记。", "結算確定後仍可編輯這些筆記。", "정산 확정 후에도 이 메모는 편집할 수 있습니다.", "Puedes editar estas notas después de finalizar la liquidación.", "Você pode editar estas notas após finalizar o acerto."]
        case .missingEvent:
            words = ["イベントが見つかりません", "Event Not Found", "找不到活动", "找不到活動", "이벤트를 찾을 수 없습니다", "Evento no encontrado", "Evento não encontrado"]
        }
        return text(ja: words[0], en: words[1], zhHans: words[2], zhHant: words[3], ko: words[4], es: words[5], pt: words[6])
    }
}
