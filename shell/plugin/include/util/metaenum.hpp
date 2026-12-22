#pragma once

#include <qmetaobject.h>
#include <qmetatype.h>
#include <qvariant.h>

namespace util {

inline QMetaEnum metaEnumFor(const QMetaType& type) {
    const auto* meta = type.metaObject();
    if (!meta)
        return {};

    auto name = QByteArray(type.name());
    if (const auto scope = name.lastIndexOf("::"); scope >= 0)
        name = name.mid(scope + 2);

    return meta->enumerator(meta->indexOfEnumerator(name.constData()));
}

inline bool isSupportedEnum(const QMetaType& type) {
    if (!type.flags().testFlag(QMetaType::IsEnumeration))
        return false;

    const auto metaEnum = metaEnumFor(type);
#if QT_VERSION >= QT_VERSION_CHECK(6, 9, 0)
    return metaEnum.isValid() && !metaEnum.is64Bit();
#else
    // Qt 6.8 and older only support 32-bit enumerations.
    return metaEnum.isValid();
#endif
}

inline const char* enumKeyFor(const QMetaEnum& metaEnum, const QVariant& value) {
#if QT_VERSION >= QT_VERSION_CHECK(6, 9, 0)
    return metaEnum.valueToKey(static_cast<quint64>(value.toLongLong()));
#else
    return metaEnum.valueToKey(value.toInt());
#endif
}

} // namespace util
